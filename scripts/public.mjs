// Re-encode the pinned public groups with their original order and registration.
// Example: node scripts/public.mjs 9 T01 photos
import {join,resolve} from 'node:path';
import {readFile,writeFile,mkdir,stat} from 'node:fs/promises';
import assert from 'node:assert/strict';
import {root,run,inner,temporary,sha,pool,app,serialize,parse} from '../src/archive.mjs';
const [modes,group,...opts]=process.argv.slice(2);
assert(modes&&group&&opts.length,'Usage: public.mjs MODES GROUP|all|pilot IMAGE_FOLDER [IMAGE_FOLDER ...] [--record]');
const data=JSON.parse(await readFile(join(root,'results/sources.json')));
const items=data.members.filter(g=>group==='all'||group==='pilot'&&['T01','T04','T07','T09'].includes(g.id)||g.id===group);
assert(items.length,'No matching group');
const record=opts.includes('--record'),dirs=opts.filter(d=>!d.startsWith('--')).map(i=>resolve(i));
const jobs=Number(process.env.RPA_JOBS||1);
assert([1,2,3,4].includes(jobs));
if(record)await mkdir(join(root,'results/public'),{recursive:true});
const tasks=modes.split(',').map(Number).flatMap(m=>items.map(g=>({m,g})));
const result=await pool(tasks,jobs,async({m,g})=>{
 assert(Number.isInteger(m)&&m>=0&&m<=99&&m!==33);
 const dest=join(root,'results/public',g.id+'-m'+m+'.json');
 const exists=await stat(dest).catch(()=>null);
 const verify=async()=>{
    const rows=[];
    for(const rec of g.records){
       const src=data.rows.find(r=>r.id===rec.id),name=rec.id+'.jpg';
       const path=(await Promise.all(dirs.map(async d=>await stat(join(d,name)).then(()=>join(d,name),()=>null)))).find(Boolean);
       assert(path,'Missing '+name);
       const b=await readFile(path);assert.equal(sha(b),src.sha256);
       const side=rec.field?await readFile(join(root,rec.field)):Buffer.alloc(0);
       assert.equal(sha(side),rec.fieldHash);
       const packed=await inner(m,side,rows[rec.ref]?.path,path);
       rows.push({type:rec.field?22:21,name,size:b.length,hash:sha(b),side,ref:rec.ref,packed,path});
    }
    const archive=serialize(m,rows);parse(archive);
    await temporary(async t=>{
       const out=join(t,'trial.rpa'),d=join(t,'check');
       await writeFile(out,archive);
       await run(process.execPath,[join(root,'src/archive.mjs'),'unpack',out,d]);
       for(const r of rows)assert((await readFile(join(d,r.name))).equals(await readFile(r.path)));
    });
    return {id:g.id,mode:m,model:sha(await readFile(app(m))),sha:sha(archive),bytes:archive.length,
       payloads:rows.map(r=>r.packed.length),verified:true};
 };
 let row;
 if(record&&exists){
   row=JSON.parse(await readFile(dest));assert.equal(row.model,sha(await readFile(app(m))));assert(row.verified);
 }else{
   row=await verify();
   if(record)await writeFile(dest,JSON.stringify(row,null,2)+'\n',{flag:'wx'});
   else if(exists){
     const expected=JSON.parse(await readFile(dest));
     if(row.model!==expected.model)console.warn('Non-release executable. Checking stream identity for',g.id,m);
     assert.deepEqual({...row,model:expected.model},expected);
   }
   else{
     const p=JSON.parse(await readFile(join(root,'results',g.id+(g.id.startsWith('F')?'':'-m'+m)+'.json')));
     const z=p.results?p.results.find(x=>x.mode===m):p;
     assert.equal(z.sha,row.sha);if(z.model!==row.model)console.warn('Executable differs. Archive digest matches',g.id,m);
   }
 }
 console.log(g.id,m,row.bytes,'verified');return row;
});
for(const mode of new Set(result.map(r=>r.mode))){
 const list=result.filter(r=>r.mode===mode);
 console.log('Mode',mode,list.length,'archives',list.reduce((s,r)=>s+r.bytes,0),'bytes');
}
