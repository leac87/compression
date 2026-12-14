# Replay physical lengths with unsigned 64-bit integer arithmetic and
# half-open ranges. No original JS arithmetic coder is used. PowerShell 7+.
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
Add-Type -TypeDefinition @'
using System;
public static class AuditRanges {
    public static long Bits(byte[] x,byte[] y,int mask) {
        if (x.Length!=y.Length || x.Length>=900000) throw new ArgumentException();
        const ulong quarter=1UL<<30,half=1UL<<31;
        ulong left=0,right=1UL<<32;
        ulong total=8;
        ulong[] count=new ulong[8];
        long length=2; // flush plus the deferred bit added by termination
        for(int i=0;i<x.Length;++i){
            if(x[i]>7 || y[i]>7)throw new ArgumentException();
            if((mask & (1<<x[i]))==0)continue;
            int s=y[i];
            ulong u=(ulong)s;
            for(int k=0;k<s;k++) u+=count[k]*2;
            ulong v=u+1+2*count[s]++;
            ulong width=right-left;
            if(width<=quarter || total>=1800008)throw new Exception("range");
            right=left+width*v/total;
            left+=width*u/total;
            total+=2;
            if(left>=right) throw new Exception("collapse");
            while(true){
                ulong offset;
                if(right<=half) offset=0;
                else if(left>=half) offset=half;
                else if(left>=quarter && right<=3*quarter)offset=quarter;
                else break;
                length++;
                right=(right-offset)<<1;
                left=(left-offset)<<1;
            }
        }
        return length;
    }
    public static long Bytes(byte[] x,byte[] y,int m){
        return (Bits(x,y,m)+7)/8;
    }
    public static int Verify(byte[] data, long[] bank){
        if(data.Length%2!=0 || bank.Length!=256)throw new ArgumentException();
        int n=data.Length/2;
        byte[] x=new byte[n], y=new byte[n];
        Array.Copy(data,x,n);
        Array.Copy(data,n,y,0,n);
        for(int m=1;m<=255;m++) if(Bytes(x,y,m)!=bank[m])throw new Exception("length mismatch "+m);
        return 255;
    }
}
'@
$ledger=Get-Content -Raw "$root/budget-lab/results/streams.json"|ConvertFrom-Json
$source=(Get-Content -Raw "$root/budget-lab/results/counts.json"|ConvertFrom-Json).pairs
$count=0
foreach($item in $ledger){
  $file=Join-Path "$root/budget-lab/work" ($item.id+'.xy')
  $row=$source|Where-Object id -eq $item.id
  if((Get-FileHash -LiteralPath $file).Hash -ne $row.xy){throw 'Profile digest'}
  $count+=[AuditRanges]::Verify([IO.File]::ReadAllBytes($file),[long[]]$item.lengths)
}
if ($count -ne 5355){throw 'Incomplete bank'}
$w=Get-Content -Raw "$root/results/reversal.json"|ConvertFrom-Json
$demo=@()
foreach($variant in 'pool','split'){
  $sample=$w.$variant
  $x=[Convert]::FromHexString($sample.X)
  $y=[Convert]::FromHexString($sample.Y)
  $h=@(0,0,0,0)
  for($i=0;$i -lt 47;$i++){
    if($x[$i] -gt 1 -or $y[$i] -gt 1){throw 'demo alphabet'}
    $h[2*$x[$i]+$y[$i]]++
  }
  if(($h -join ',') -ne '20,2,0,25' -or $x.Length -ne 47 -or $y.Length -ne 47){throw 'demo counts'}
  $bits=foreach($mask in 3,1,2){[AuditRanges]::Bits($x,$y,$mask)}
  $a=42+[AuditRanges]::Bytes($x,$y,3)
  $b=45+[AuditRanges]::Bytes($x,$y,1)+[AuditRanges]::Bytes($x,$y,2)
  if($a -ne $sample.pooled -or $b -ne $sample.split -or ($a -lt $b) -ne ($variant -eq 'pool')){throw 'demo length'}
  $demo+=[ordered]@{name=$variant;bits=$bits;pooledBytes=$a;splitBytes=$b}
}
$out=[ordered]@{matchedCells=$count;profiles=$ledger.Count;example=$demo}
$out|ConvertTo-Json -Depth 5|Set-Content "$root/results/integer-replay.json" -Encoding utf8NoBOM
Write-Output ($out|ConvertTo-Json -Depth 5 -Compress)
