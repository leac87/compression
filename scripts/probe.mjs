// Build an opt-in counter instrument for the single-sign mode, for public tests.
// Run only as the final step of a dedicated build, after the normal source patch.
import {readFile,writeFile,copyFile} from 'node:fs/promises';
import assert from 'node:assert/strict';
const base=new URL('../tools/condition/',import.meta.url);
async function patch(name,a,b){
 const f=new URL(name,base),s=(await readFile(f,'utf8')).replaceAll('\r','');
 assert.equal(s.split(a).length,2,a);
 await writeFile(f,s.replace(a,b));
}
await copyFile(new URL('../src/probe.h',import.meta.url),new URL('probe.h',base));
await patch('pjav7c.c','#include "relation.h"','#include "relation.h"\n#include "probe.h"');
await patch('pjav7c_loop.h','            neg=ebit(dc,scored,v<0);',
'            neg=ebit(dc,scored,v<0);\n            audit_sign(ph,pos,scored,neg,cm,amp,q);');
await patch('pjav7.pas','function lab_bytes: SizeInt; cdecl; external;',`function lab_bytes: SizeInt; cdecl; external;
function audit_counters: Pointer; cdecl; external;
procedure SaveAudit;
var path:String; f:TFileStream;
begin
  path:=GetEnvironmentVariable('RPA_AUDIT');
  if path='' then Exit;
  if FileExists(path) then raise Exception.Create('Existing counters');
  f:=TFileStream.Create(path,fmCreate);
  try f.WriteBuffer(audit_counters^,64*3*8); finally f.Free; end;
end;`);
await patch('pjav7.pas','\nend.','\nfinalization\n  SaveAudit;\nend.');
