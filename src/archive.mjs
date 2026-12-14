// Regression harness and small research container. Integer maps and packed
// photographs are stored inside each archive. No external reference on restore.
import {readFile,writeFile,mkdir,mkdtemp,rm,copyFile} from 'node:fs/promises';
import {createHash} from 'node:crypto';
import {spawn} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {join,resolve,basename} from 'node:path';
import {tmpdir} from 'node:os';
import assert from 'node:assert/strict';
export const root=fileURLToPath(new URL('../',import.meta.url));
export const sha=b=>createHash('sha256').update(b).digest('hex');
export const app=m=>join(root,'tools','model'+m+'.exe');
const valid=s=>Buffer.byteLength(s)<=230&&/\.jpe?g$/i.test(s)&&!/^[. ]|[\/\\:*?"<>|\u0000-\u001f\u007f-\u009f\u202a-\u202e\u2066-\u2069]/u.test(s)&&!/^(con|prn|aux|nul|conin\$|conout\$|com[\d¹²³]|lpt[\d¹²³]) *\./i.test(s);
export const run=(cmd,args,env=process.env)=>new Promise((ok,fail)=>{
 const c=spawn(cmd,args,{env,windowsHide:true,stdio:['ignore','ignore','pipe']});let e='';
 c.stderr.on('data',x=>{e=(e+x).slice(-1500)});
 c.once('error',fail);c.once('close',r=>r===0?ok():fail(Error(basename(cmd)+' exited '+r+' '+e)));
});
export async function temporary(fn){
 const d=await mkdtemp(join(tmpdir(),'rpalbum-'));
 try{return await fn(d)}finally{await rm(d,{force:true,recursive:true})}
}
export async function pool(data,n,fn){
 const output=[];let i=0;
 await Promise.all(Array.from({length:n},async()=>{while(i<data.length){const j=i++;output[j]=await fn(data[j])}}));
 return output;
}
export function parse(buf){
 const head=buf.toString('ascii',0,8),n=buf.readUInt32LE(8);
 assert((head==='ALBJ0002'||/^RPJA\d{4}$/.test(head))&&n>=1&&n<1000);
 assert.equal(sha(buf.subarray(0,-32)),buf.subarray(-32).toString('hex'));
 const mode=head==='ALBJ0002'?0:Number(head.slice(4));assert(mode<=99);
 let at=12;const names=new Set(),members=[];
 for(let i=0;i<n;i++){
   const l=buf[at],type=buf[at+1],ref=buf.readUInt16LE(at+2),size=buf.readUInt32LE(at+4),z=buf.readUInt32LE(at+8);
   assert(type===21?ref===65535:type===22&&ref<i);
   assert(z>0&&size>0&&size<134217729&&at+44+l+z<=buf.length-32);
   const hash=buf.subarray(at+12,at+44).toString('hex'),name=buf.toString('utf8',at+44,at+44+l);
   assert(valid(name)&&Buffer.from(name).equals(buf.subarray(at+44,at+44+l))&&!names.has(name.toUpperCase()));names.add(name.toUpperCase());
   at+=44+l;const payload=buf.subarray(at,at+z);at+=z;
   const k=type===22?4+payload.readUInt32LE(0):0;
   assert(k<=1000004&&k<z);
   members.push({type,ref,name,size,hash,side:payload.subarray(0,k),packed:payload.subarray(k)});
 }
 assert.equal(at+32,buf.length);
 return {mode,members};
}
export function serialize(mode,members){
 assert(Number.isInteger(mode)&&mode>=0&&mode<=99);
 const h=Buffer.alloc(12);h.write('RPJA'+String(mode).padStart(4,'0'));h.writeUInt32LE(members.length,8);
 const list=[h];
 for(const {name,ref,type,side,size,hash,packed} of members){
  assert(valid(name));
  const p=Buffer.alloc(44);p[0]=Buffer.byteLength(name);p[1]=type;p.writeUInt16LE(ref,2);
  p.writeUInt32LE(size,4);p.writeUInt32LE(side.length+packed.length,8);Buffer.from(hash,'hex').copy(p,12);
  list.push(p,Buffer.from(name),side,packed);
 }
 const body=Buffer.concat(list);
 return Buffer.concat([body,Buffer.from(sha(body),'hex')]);
}
export async function inner(mode,side,parent,source,compressed){
 return temporary(async d=>{
  const e={...process.env};delete e.ALBJ_REPLAY;delete e.RPA_AUDIT;
  if(side.length){
   assert(parent);const packet=join(d,'field'),project=join(d,'ref');
   await writeFile(packet,side.subarray(4));
   await run(join(root,'tools/projector.exe'),['project',packet,project,'mesh',parent],e);
   e.ALBJ_REPLAY=project;
  }
  const blob=join(d,'out.pja'),out=join(d,'out.jpg');
  if(compressed){
   await writeFile(blob,compressed);
   await run(app(mode),['x','--threads=1',blob,'-o',out],e);
   return readFile(out);
  }
  // PJA stores the extension. Canonicalize it just as the Rust client does.
  const local=join(d,'in.jpg');await copyFile(source,local);
  await run(app(mode),['a','--threads=1',local,'-o',blob],e);
  return readFile(blob);
 });
}
export async function unpack(path,dest){
 const {mode,members}=parse(await readFile(path));
 await mkdir(dest); // a new directory only
 const previous=[];
 for(const m of members){
   const b=await inner(mode,m.side,previous[m.ref],null,m.packed);
   assert.equal(b.length,m.size);assert.equal(sha(b),m.hash);
   const output=join(dest,m.name);await writeFile(output,b,{flag:'wx'});previous.push(output);
 }
 return previous;
}
export async function code(mode,members,paths){
 const out=[];
 for(const [i,m] of members.entries()){
  const packed=await inner(mode,m.side,paths[m.ref],paths[i]);
  out.push({...m,packed});
 }
 return serialize(mode,out);
}
async function cli(){
 const [verb,...args]=process.argv.slice(2);
 if(verb==='unpack'&&args.length===2)return unpack(...args);
 if(verb==='convert'&&args.length===3){
  const [which,input,out]=args;
  return temporary(async d=>{
   const {members}=parse(await readFile(input));
   const paths=await unpack(input,join(d,'src'));
   const bytes=await code(Number(which),members,paths);
   const test=join(d,'test.rpa');await writeFile(test,bytes);await unpack(test,join(d,'check'));
   await writeFile(out,bytes,{flag:'wx'});
  });
 }
 if(verb==='pack'&&args.length>=3){
  const [which,out,...paths]=args;
  const members=await Promise.all(paths.map(async f=>{
   const b=await readFile(f);
   return {name:basename(f),ref:65535,type:21,side:Buffer.alloc(0),size:b.length,hash:sha(b)};
  }));
  const data=await code(Number(which),members,paths);
  await temporary(async d=>{const test=join(d,'test.rpa');await writeFile(test,data);await unpack(test,join(d,'check'))});
  await writeFile(out,data,{flag:'wx'});return;
 }
 throw Error('pack MODE OUT.rpa FILE.jpg ... | convert MODE IN.alb OUT.rpa | unpack IN.rpa NEW_FOLDER');
}
if(process.argv[1]&&resolve(process.argv[1])===fileURLToPath(import.meta.url))await cli();
