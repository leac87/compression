// Offline structural checks. No network or media inputs.
import assert from 'node:assert/strict'
import {readFile, readdir} from 'node:fs/promises'
const root = new URL('./', import.meta.url)
const files = await readdir(root)
const published = ['related-work.md','seams.md','reflection.md','patents.md','search-ledger.md']
const load = name => readFile(new URL(name, root), 'utf8')
const [code,patents,snapshot,queryParts,pages] = await Promise.all([
    ...['source-audit.json','patent-records.json','local-manifest.json'].map(name=>load(name).then(JSON.parse)),
    Promise.all(files.filter(x=>/^queries-\d+-\d+\.jsonl$/.test(x)).sort().map(load)),
    Promise.all(published.map(load))
])
const groups = queryParts.flatMap(s=>s.trim().split(/\r?\n/).map(line=>JSON.parse(line)))
groups.forEach((g,i)=>{
    assert.equal(g.id,'L'+String(i+1).padStart(2,'0'))
    assert(g.UTC && (g.search || g.open || g.find))
    assert(!/\bturn\d+(search|view)/.test(JSON.stringify(g)))
    for (const item of (g.find || g.open || [])) assert(/^https?:\/\//.test(item.url))
})
const terms = groups.flatMap(g=>g.search || [])
const opens = groups.flatMap(g=>g.open || [])
const finds = groups.flatMap(g=>g.find || [])
assert.deepEqual([groups.length,terms.length,new Set(terms).size,opens.length,finds.length],[226,282,282,45,126])
const {summary,sources} = code
assert.equal(summary.numTags,36)
assert.equal(summary.taggedPascal,36)
assert.equal(summary.taggedV7,28)
assert.deepEqual(summary.errors,[])
const publishedURLs = new Map(sources.filter(x=>x.http===200).map(x=>[x.url,x]))
for (const key of ['pja916','pja916model','pja916jpeg']) {
    const ref = sources.find(x=>x.key===key)
    assert.equal(ref.revision,summary.head)
    const local = snapshot.files.find(x=>x.group==='relation'&&x.path==='tools/pja/'+ref.path)
    assert.equal(local.sha256,ref.sha256)
}
const ids = new Set(patents.records.map(x=>x.publication))
const families = new Set(patents.records.map(x=>x.family))
assert.deepEqual([ids.size,families.size],[55,40])
assert(patents.records.every(x=>x.http===200 && x.family && x.publicationDate && x.title))
let links=0, codeLinks=0, patentLinks=0
for(const [i,s] of pages.entries()) {
    assert(!/\bturn\d+(search|view)/.test(s))
    let columns
    for (const row of s.split(/\r?\n/)) {
        if (row.startsWith('|')) {
            const items=row.split('|').length
            columns??=items
            assert.equal(items,columns,published[i]+' table at '+row.slice(0,75))
        } else columns=undefined
    }
    for (const m of s.matchAll(/\[[^\]]+\]\(([^\s)]+)\)/g)) {
        const addr=m[1]
        links++
        if (!/^https?:\/\//.test(addr)) {
            assert(files.includes(addr.split('#')[0]),'Missing '+addr)
            continue
        }
        const url=new URL(addr)
        if (url.hostname==='patents.google.com') {
            assert(ids.has(url.pathname.split('/')[2]),addr)
            patentLinks++
        }
        if (url.hostname==='github.com' && url.pathname.includes('/blob/')) {
            const rec=publishedURLs.get(addr.split('#')[0])
            assert(rec,'Unaudited source '+addr)
            const range=url.hash.match(/^#L(\d+)(?:-L(\d+))?$/)
            if (range) assert(Number(range[2]??range[1])<=rec.lines,addr)
            codeLinks++
        }
    }
}
console.log({groups:groups.length,queries:terms.length,searchGroups:groups.filter(x=>x.search).length,
  openTargets:opens.length,findTargets:finds.length,readerGroupsWithUnavailableBlock:groups.filter(x=>x.result?.includes('unavailable')).length,
  tags:summary.numTags,legacy:summary.taggedPascal,v7:summary.taggedV7,
  records:ids.size,familyIDs:families.size,localFiles:snapshot.files.length,links,codeLinks,patentLinks})
