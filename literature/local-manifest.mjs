// Run with arguments [relation-lab folder] [optimizer folder].
// Collect SHA-256 only for the explicit text/code and source-archive names below.
import {readFile,writeFile} from 'node:fs/promises'
import {join} from 'node:path'
import {createHash} from 'node:crypto'
const [relation,optimizer]=process.argv.slice(2)
if(!relation||!optimizer)throw Error('Supply the two source folders')
const paths={
  relation:['README.md','notes/Method.md','notes/Design.md','notes/Matched.md','notes/Lock.md','notes/Update.md',
    'src/relation.h','src/spatial.h','src/signed-v1.h','src/basis.h','src/conditional.h','scripts/adapt.mjs',
    'scripts/basis.mjs','scripts/build.ps1','scripts/match.mjs','scripts/upstream.mjs','scripts/pja.ps1',
    'tools/pja-src.zip','tools/pja/pas/pjav7c_loop.h','tools/pja/pas/pjamodel.pas','tools/pja/pas/pjajpeg.pas'],
  optimizer:['src/relation.h','src/spatial.h','src/signal.h','scripts/adapt.mjs','scripts/build.ps1','scripts/match.mjs'],
  earlier:['notes/Priority.md','notes/Statement.md','budget-lab/notes/Priority.md','budget-lab/notes/Engineering.md']
}
const dirs={relation,optimizer,earlier:join(relation,'..','prepublication')}
const files=await Promise.all(Object.entries(paths).flatMap(([group,names])=>names.map(async path=>{
 const data=await readFile(join(dirs[group],path))
 return {group,path,bytes:data.length,sha256:createHash('sha256').update(data).digest('hex')}
})))
const out={retrievedUTC:new Date().toISOString(),files}
await writeFile(new URL('./local-manifest.json',import.meta.url),JSON.stringify(out,null,2)+'\n')
console.log(out.retrievedUTC, files.length,'sources fingerprinted')
