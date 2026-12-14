// Public code audit. Node.js 22+, no dependencies. Reads text only, never executes it.
// Output consists of identifiers, source hashes and line locations, not source files.
import { createHash } from 'node:crypto'
import { writeFile } from 'node:fs/promises'
const fixed = {
  "idiff": [
    "DDDCai/VLDB-2027-ImageDelta",
    "d0d692ef7e23a3b3cc0045ffbfd16c28c56ae55f",
    "src/diff/diff_compass.c"
  ],
  "irest": [
    "DDDCai/VLDB-2027-ImageDelta",
    "d0d692ef7e23a3b3cc0045ffbfd16c28c56ae55f",
    "src/restore/restore_compass.c"
  ],
  "icomp": [
    "DDDCai/VLDB-2027-ImageDelta",
    "d0d692ef7e23a3b3cc0045ffbfd16c28c56ae55f",
    "src/compress/compress_adaptive.c"
  ],
  "igd": [
    "DDDCai/imDedup_plus",
    "d1a7ea74bf56c4924a8d0dda327614ad1a9e62df",
    "idelta.c"
  ],
  "pja001": [
    "YadeWira/PJA",
    "0776d32152785101e8a5046d6ba2da608db3d365",
    "pas/pjacoef.inc"
  ],
  "pja010": [
    "YadeWira/PJA",
    "3d2676eb2a5449b48db677429a5293472b9da55d",
    "pas/pjav7c_loop.h"
  ],
  "pja916": [
    "YadeWira/PJA",
    "f73091dd138ad446ab3b0b1d9b14e93975505d6e",
    "pas/pjav7c_loop.h"
  ],
  "lep": [
    "dropbox/lepton",
    "f34c7f42d2e0d688239cb880648dc152713c4eae",
    "src/vp8/model/model.hh"
  ],
  "rust": [
    "microsoft/lepton_jpeg_rust",
    "ce9584042c4c23abd40e71af21f74992458b29d2",
    "lib/src/structs/model.rs"
  ],
  "rustprob": [
    "microsoft/lepton_jpeg_rust",
    "ce9584042c4c23abd40e71af21f74992458b29d2",
    "lib/src/structs/probability_tables.rs"
  ],
  "brunsli": [
    "google/brunsli",
    "c18b9625ef045b0b89ebb4439ae2339e2160df71",
    "c/enc/brunsli_encode.cc"
  ],
  "paq": [
    "hxim/paq8px",
    "a6e1bf1e1dca7964573fdca1c8d41814b3237521",
    "src/model/JpegModel.cpp"
  ],
  "pack": [
    "packjpg/packJPG",
    "584297f3d46ddf8d95f84405332330f49c2ad36d",
    "source/pjg_codec.cpp"
  ],
  "paqh": [
    "hxim/paq8px",
    "a6e1bf1e1dca7964573fdca1c8d41814b3237521",
    "src/model/JpegModel.hpp"
  ],
  "pja0008": [
    "YadeWira/PJA",
    "v0.0.8",
    "pas/pjacoef.inc"
  ],
  "pja916c": [
    "YadeWira/PJA",
    "f73091dd138ad446ab3b0b1d9b14e93975505d6e",
    "pas/pjav7c.c"
  ],
  "pja916i": [
    "YadeWira/PJA",
    "f73091dd138ad446ab3b0b1d9b14e93975505d6e",
    "pas/pjacoef.inc"
  ],
  "pja916model": [
    "YadeWira/PJA",
    "f73091dd138ad446ab3b0b1d9b14e93975505d6e",
    "pas/pjamodel.pas"
  ],
  "pja916jpeg": [
    "YadeWira/PJA",
    "f73091dd138ad446ab3b0b1d9b14e93975505d6e",
    "pas/pjajpeg.pas"
  ]
}
const time = new Date().toISOString()
const sha = bytes => createHash('sha256').update(bytes).digest('hex')
const api = async suffix => {
  const url = 'https://api.github.com/repos/YadeWira/PJA/' + suffix
  const res = await fetch(url, {signal: AbortSignal.timeout(30000)})
  if (!res.ok) throw Error(url + ' status ' + res.status)
  return res.json()
}
const [latest,head,tags] = await Promise.all([api('releases/latest'),api('commits?per_page=5'),api('tags?per_page=100')])
const records = Object.entries(fixed).map(([key,arr])=>({key,arr}))
// Identify every PJA tag's interior sign branch in the old Pascal loop and in V7.
// A 404 is recorded as an absent file. All other errors are reported verbatim.
for (const tag of tags) for (const file of ['pas/pjacoef.inc','pas/pjav7c_loop.h']) {
  records.push({key:tag.name,arr:['YadeWira/PJA',tag.commit.sha,file]})
}
const scan = async ({key,arr}) => {
  const [repo,revision,path]=arr
  const url = 'https://raw.githubusercontent.com/'+arr.join('/')
  const row = {key,repo,revision,path,url}
  try {
    const r=await fetch(url,{signal:AbortSignal.timeout(22000)})
    row.http=r.status
    if(!r.ok)return row
    const bytes=Buffer.from(await r.arrayBuffer())
    row.sha256=sha(bytes)
    const source=bytes.toString('utf8').split(/\r?\n/)
    row.lines=source.length
    const find = re => source.flatMap((s,i)=>re.test(s)?[i+1]:[])
    const tests = {
      directInterior:/iSign\[.*FN\(direct\)/,
      neighborInterior:/m\.sign\[kb \* 9 \+ ctx\]/i,
      directHalf:/BITP\(dc,\s*32768,/,
      signTerms:/\bsign\b|sgn3\b|sign_ctx|sign_counts|sgn_store|mod_sgn|sgn\[|iSign\[|\.sign\[/i,
      projection:/compute_lak|ACPredictContext|sumU\[|sumV\[|inBlockNeighbours|neighbourLog|lcp\[4\]/,
      imageDelta:/diff_adaptive_dct_sub|restore_by_adaptive|compress_adaptive_dct_sub/
    }
    row.locators=Object.fromEntries(Object.entries(tests).map(([k,re])=>[k,find(re)]).filter(([k,x])=>x.length && (key[0]!=='v'||['directInterior','neighborInterior'].includes(k))))
    row.url='https://github.com/'+repo+'/blob/'+revision+'/'+path
    return row
  }catch (e){return {...row,error:String(e)}}
}
const sources=[]
for (let i=0; i<records.length; i+=6) sources.push(...await Promise.all(records.slice(i,i+6).map(scan)))
const summary = {retrievedUTC:time,latest:latest.tag_name,releasePublished:latest.published_at,
   releaseURL:latest.html_url,head:head[0].sha,numTags:tags.length,
   taggedPascal:sources.filter(x=>x.key.startsWith('v')&&x.locators?.neighborInterior).length,
   taggedV7:sources.filter(x=>x.key.startsWith('v')&&x.locators?.directInterior).length,
   absent:sources.filter(x=>x.http===404).length,errors:sources.filter(x=>x.error||![200,404].includes(x.http)).map(x=>[x.key,x.path,x.http,x.error])
}
await writeFile(new URL('./source-audit.json',import.meta.url),JSON.stringify({summary,sources},null,2)+'\n')
console.log(summary)
