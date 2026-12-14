// Public metadata comparison only. No inference about legal status or claim scope.
// The family identifier below is supplied by Google Patents. It is not a legal test.
import {writeFile} from 'node:fs/promises'
const publications = [
  "GB2602246A",
  "EP4107955A1",
  "WO2019185980A1",
  "US11223849B2",
  "US20150341652A1",
  "EP3146719A1",
  "CN121619432A",
  "CN117857794A",
  "US20200382797A1",
  "AU2021202035B2",
  "US20260323019A1",
  "US20260292198A1",
  "WO2026087534A1",
  "US20250234008A1",
  "EP3738311A1",
  "US20240298009A1",
  "US20260019643A1",
  "EP3560198B1",
  "US20260261677A1",
  "WO2025209325A1",
  "EP4505714A1",
  "EP3741123B1",
  "US20260361918A1",
  "CN118264810A",
  "CN121128161A",
  "CN117981319A",
  "JP2024534458A",
  "KR102419112B1",
  "WO2023023039A1",
  "EP3183879A1",
  "US20160277736A1",
  "EP1815398A2",
  "JP2019522908A",
  "EP4508851A1",
  "US20260156298A1",
  "US20220353547A1",
  "US20220210414A1",
  "WO2019172798A1",
  "WO2019172797A1",
  "JP2009260747A",
  "US20250274583A1",
  "EP3056006B1",
  "WO2019135930A1",
  "US20210014509A1",
  "KR102492116B1",
  "EP3750319A1",
  "EP1922874A2",
  "EP4122196A1",
  "US20240195975A1",
  "US20250039460A1",
  "US20250254325A1",
  "WO2025199745A1",
  "EP4445610A1",
  "WO2018136128A1",
  "US20200236350A1"
]
const retrievedUTC = new Date().toISOString()
const strip = s => s?.replace(/<[^>]+>/g,' ').replaceAll('&amp;','&').replace(/\s+/g,' ').trim()
async function readPublication(publication) {
  const url = 'https://patents.google.com/patent/'+publication+'/en'
  const obj={publication,url}
  try {
    const r = await fetch(url,{signal:AbortSignal.timeout(25000)})
    obj.http=r.status
    if (!r.ok) return obj
    const h=await r.text()
    const values = key => [...h.matchAll(new RegExp('<(?:dd|time) itemprop="'+key+'"[^>]*>([\\s\\S]*?)<\\/(?:dd|time)>','gi'))].map(m=>strip(m[1]))
    obj.title=strip(h.match(/<title>([\s\S]*?)<\/title>/i)?.[1]).replace(publication+' - ','').replace(' - Google Patents','')
    obj.publicationDate=values('publicationDate')[0]
    obj.reportedPriorityDate=values('priorityDate')[0]
    obj.family=h.match(/itemprop="family"[\s\S]*?<h2>ID=([^<]+)/)?.[1]
    obj.inventors=values('inventor')
    obj.originalAssignee=values('assigneeOriginal')
    return obj
  }catch(e) {return {...obj,error:String(e)}}
}
const records=[]
for(let i=0;i<publications.length;i+=4) records.push(...await Promise.all(publications.slice(i,i+4).map(readPublication)))
await writeFile(new URL('./patent-records.json',import.meta.url),JSON.stringify({retrievedUTC,records},null,2)+'\n')
console.log(records.length, 'publications screened')
console.log('missing date or family',records.filter(v=>!v.publicationDate || !v.family).map(v=>v.publication))
