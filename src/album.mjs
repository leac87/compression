// Public test client: a fixed independent model or registration-based small album.
// A new archive is written only after verifying all originals, including metadata.
import {readFile,writeFile,stat} from 'node:fs/promises';
import {join,basename,resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
import {root,run,temporary,sha,inner,serialize,unpack,parse,code} from './archive.mjs';
const executable=join(root,'tools/projector.exe');
const mode=9;
async function choosePython(){
 if(process.env.RPJA_PYTHON)return process.env.RPJA_PYTHON;
 for(const p of [join(root,'tools/py/python.exe')]){
  if(await stat(p).catch(()=>null))return p;
 }
 return 'python';
}
function cost(row){return row.packed.length+row.side.length}
async function candidate(src,ref,step,python){
 return temporary(async tmp=>{
   const grid=join(tmp,'grid'),field=join(tmp,'field');
   await run(python,[join(root,'scripts/align.py'),src,ref,grid,String(step)]);
   await run(executable,['field',src,field,'mesh',ref,grid]);
   const array=await readFile(field);
   const len=Buffer.alloc(4);len.writeUInt32LE(array.length);
   const side=Buffer.concat([len,array]);
   const packed=await inner(mode,side,ref,src);
   return {side,packed,type:22};
 });
}
function solve(anchors,edges){
 const n=anchors.length,labels=Array(1<<n);labels[0]={price:0,list:[]};
 for(let s=0;s<labels.length-1;s++)for(let i=0;i<n;i++)if(!(s&(1<<i))){
   let p=anchors[i],ref=65535;
   for(let r=0;r<labels[s].list.length;r++){
     const j=labels[s].list[r].i,alt=edges[i][j];
     if(alt&&cost(alt)<cost(p)){p=alt;ref=r}
   }
   const t=s|(1<<i),price=labels[s].price+cost(p);
   if(!labels[t]||price<labels[t].price)labels[t]={price,list:[...labels[s].list,{i,...anchors[i],...p,ref}]};
 }
 return labels.at(-1).list;
}
async function create(input,out,mesh,steps){
 assert(input.length>0&&input.length<=(mesh?6:100),'Use 1-6 files for alignment or 1-100 for independent coding');
 const names=new Set(),anchors=[];
 const python=mesh?await choosePython():null;
 for(const path of input){
   const name=basename(path);
   assert(!names.has(name.toLowerCase()),'Duplicate names');names.add(name.toLowerCase());
   const source=await readFile(path);
   assert(source.length<134217729&&source[0]===255&&source[1]===216,'Expected JPEG');
   const packed=await inner(mode,Buffer.alloc(0),null,path);
   anchors.push({name,ref:65535,type:21,hash:sha(source),size:source.length,packed,side:Buffer.alloc(0)});
 }
 const edges=input.map(()=>[]);
 if(mesh){
  for(let i=0;i<input.length;i++)for(let j=0;j<input.length;j++)if(i!==j){
   for(const step of steps){
    try{
      const c=await candidate(input[i],input[j],step,python);
      if(cost(c)<cost(edges[i][j]||anchors[i]))edges[i][j]=c;
    }catch(e){console.warn('No alignment candidate',i,j,step,e.message.slice(-230))}
   }
  }
 }
 const list=mesh?solve(anchors,edges):anchors;
 const data=serialize(mode,list);parse(data);
 await temporary(async d=>{
  const a=join(d,'trial.rpa'),u=join(d,'output');
  await writeFile(a,data);
  await run(process.execPath,[join(root,'src/archive.mjs'),'unpack',a,u]);
  for(const f of input)assert((await readFile(join(u,basename(f)))).equals(await readFile(f)),'byte comparison failed');
 });
 await writeFile(out,data,{flag:'wx'});
 console.log(JSON.stringify({members:list.map(x=>({name:x.name,parent:x.type===22?list[x.ref].name:null,side:x.side.length,bytes:cost(x)})),bytes:data.length,original:anchors.reduce((s,x)=>s+x.size,0),verified:true,sha256:sha(data)},null,2));
}
const [op,path,...args]=process.argv.slice(2);
if(op==='unpack'&&args.length===1)await unpack(path,args[0]);
else if(['pack','album','search'].includes(op)&&args.length)await create(args.map(x=>resolve(x)),resolve(path),op!=='pack',op==='search'?[296,320,-96]:[320]);
else throw Error('pack | album | search  NEW.rpa INPUT1.jpg [INPUT2.jpg ...]  or  unpack ARCHIVE.rpa NEW_DIRECTORY');
