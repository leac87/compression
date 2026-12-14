// Apply local model hooks to a clean checkout. Pinned upstream in pja.ps1.
import {readFile,writeFile,copyFile,mkdir} from 'node:fs/promises';
import {resolve,dirname} from 'node:path';
import {fileURLToPath} from 'node:url';
const base=resolve(dirname(fileURLToPath(import.meta.url)),'..');
const from=resolve(base,'tools/pja/pas'), to=resolve(base,'tools/condition');
await mkdir(to,{recursive:true});
const load=async f=>(await readFile(resolve(from,f),'utf8')).replaceAll('\r\n','\n');
const save=(f,s)=>writeFile(resolve(to,f),s);
let [loop,c,pas,model]=await Promise.all(['pjav7c_loop.h','pjav7c.c','pjav7.pas','pjamodel.pas'].map(load));
function sub(s,a,b,n=1){
    if(s.split(a).length-1!==n)throw new Error('Unexpected patch site '+a);
    return s.replaceAll(a,b);
}
model=sub(model,'    lumaD, prevD: PByte;', '    projection: PByte;\n    size: SizeInt;\n    state: Pointer;\n    lumaD, prevD: PByte;');
c=sub(c,'const int16_t *lumaC, *prevC; const uint8_t *lumaD, *prevD;',
'const int16_t *lumaC, *prevC; const uint8_t *projection; intptr_t size; void *state; const uint8_t *lumaD, *prevD;');
c=sub(c,'#define TARGET\n','#include "conditional.h"\n#define TARGET\n');
pas=sub(pas,'uses SysUtils, pjaarith,','uses SysUtils, Classes, pjaarith,');
pas=sub(pas,'function Code(encoding: Boolean;',`var imageReplay: TBytes;
function lab_bytes: SizeInt; cdecl; external;
procedure LoadReplay;
var stream: TFileStream; path: String;
begin
  path := GetEnvironmentVariable('ALBJ_REPLAY');
  if path='' then Exit;
  stream := TFileStream.Create(path, fmOpenRead or fmShareDenyWrite);
  try
    if (stream.Size<32) or (stream.Size>210000000) then raise Exception.Create('Replay length');
    SetLength(imageReplay, stream.Size);
    stream.ReadBuffer(imageReplay[0], Length(imageReplay));
  finally
    stream.Free;
  end;
end;
function Code(encoding: Boolean;`);
pas=sub(pas,'var e: TV7Encoder; enc: ^TArithEncoder;\nbegin\n  if not encoding then\n    Exit(pjav7_component_d',
`var e: TV7Encoder; enc: ^TArithEncoder; stateBuffer: TBytes;
begin
  wk.projection := nil; wk.size := 0; wk.state := nil;
  if Length(imageReplay)>0 then begin
    SetLength(stateBuffer,lab_bytes);
    wk.projection := @imageReplay[0];
    wk.size := Length(imageReplay);
    wk.state := @stateBuffer[0];
  end;
  if not encoding then
    Exit(pjav7_component_d`);
pas=sub(pas,'initialization\n  V7Retable;','initialization\n  LoadReplay;\n  V7Retable;');
loop=sub(loop,'#define BITP(cd, p16, b) ebit(cd, p16, b)','#define BITP(cd, p16, b) lab_encode(phi, cd, p16, b)');
loop=sub(loop,'#define BITP(cd, p16, b) dbit(cd, p16)','#define BITP(cd, p16, b) lab_decode(phi, cd, p16)');
loop=loop.replace(/(FN\((?:one|avg2|direct|mixn|mantissa|mantissai)\)\()CD_T \*dc,/g,'$1lab_model *phi, CD_T *dc,')
         .replace(/(FN\((?:one|avg2|direct|mixn|mantissa|mantissai)\)\()dc,/g,'$1phi, dc,');
const before=(key,cmd,n)=>{loop=sub(loop,key,cmd+'\n'+key,n)};
before('  int q[64];',`  lab_model *phi=(lab_model*)wk->state;
  const int16_t *all=lab_source(wk,bw,bh);
  if (phi && !all) return 0;`);
before('      int16_t *b = coef + base;',`      const int16_t *ref=phi?all+base:0;
      if(phi){
        lab_begin(phi,bx,haveA,wk->lumaC!=0);
        int nz=0;
        for(int j=0;j<49;j++) nz+=iabs(ref[T.interior[j]])>=4;
        lab_value(phi,3,0,nz*8);
      }`);
before('        if (!FN(mixn)(phi, dc, m->wNz', '        if(phi)lab_event(phi,1,e,1<<e);');
loop=sub(loop,'for (int k = e - 2; k >= 0; k--) node =','for (int k = e - 2; k >= 0; k--) { if(phi)lab_event(phi,2,k,(2*node+1)<<k); node =');
loop=sub(loop,'(nT >> k) & 1);','(nT >> k) & 1); }');
before('        int left = T.interiorLeft', '        if(phi){lab_value(phi,0,clip(kb,7),ref[k]);lab_event(phi,0,0,1);}');
before('            if (!FN(mixn)(phi, dc, m->wExpo','            if(phi)lab_event(phi,1,i,1<<i);');
before('    int b = i == e - 2 ?', '    if(phi)lab_event(phi,2,i,r|(1<<i));',2);
before('          int neg = ls !=', '          if(phi)lab_event(phi,3,i,x);');
before('        }\n      }\n      if (rem > 0)', '          if(phi)lab_done(phi,b[k]);');
loop=sub(loop,'          if(phi)lab_done(phi,b[k]);\n        }\n      }\n      if (rem > 0)', '        }\n        if(phi)lab_done(phi,bit?b[k]:0);\n      }\n      if (rem > 0)');
before('        if (ENC) for (int i = 1; i <= 7; i++) cT',`        if(phi){
          int nz=0;
          for(int j=1;j<=7;j++)nz+=iabs(ref[T.unzig[et?j*8:j]])>=4;
          lab_value(phi,4,et,nz*8);
        }`);
before('          int bit = FN(mixn)(phi, dc, m->wECnt','          if(phi)lab_event(phi,2,i,((cnode << 1)|1)%(8>>i)<<i);');
before('        if (erem[et] >= eleft[et])','        if(phi){lab_value(phi,1,ep/2,ref[k]);lab_event(phi,0,0,1);}');
before('            if (!FN(mixn)(phi, dc, m->wEExpo','            if(phi)lab_event(phi,1,i,1<<i);');
before('              int bt = j ==','              if(phi)lab_event(phi,2,j,x|(1<<j));');
before('          int neg = FN(avg2)','          if(phi)lab_event(phi,3,i,x);');
loop=sub(loop,'        }\n      }\n      zm = nzmask(b) & T.edgeZz;', '        }\n        if(phi)lab_done(phi,bit?b[k]:0);\n      }\n      zm = nzmask(b) & T.edgeZz;');
before('      if (FN(mixn)(phi, dc, m->wDcZero','      if(phi){lab_value(phi,2,0,lab_dc(b,ref,bw,haveL,haveA)-8*(int)pred);lab_event(phi,0,0,1);}');
before('          if (!FN(mixn)(phi, dc, m->wDcExpo','          if(phi)lab_event(phi,1,i,1<<i);');
before('        res = FN(avg2)','        if(phi)lab_event(phi,3,i,x);');
await Promise.all([save('pjav7c_loop.h',loop),save('pjav7c.c',c),save('pjav7.pas',pas),save('pjamodel.pas',model),
    copyFile(resolve(base,'src/conditional.h'),resolve(to,'conditional.h'))]);
