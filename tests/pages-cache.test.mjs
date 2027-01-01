import test from 'node:test'
import assert from 'node:assert/strict'
import {mkdtempSync,readFileSync,writeFileSync,mkdirSync,copyFileSync,rmSync} from 'node:fs'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {execFileSync} from 'node:child_process'
import {createHash} from 'node:crypto'
import vm from 'node:vm'

test('Pages stamp, upgrade, failed asset integrity and offline fallback',t=>{
  const dir=mkdtempSync(join(tmpdir(),'lg404-'))
  t.after(()=>rmSync(dir,{recursive:true,force:true}))
  const scope='https://example.org/La-Garriga-404/'
  const url=path=>new URL(path,scope).href
  const stores=new Map([['another-project',new Map()],['la-garriga-404-pwa-v1',new Map()]])
  const caches={
    keys:async()=>[...stores.keys()],
    delete:async name=>stores.delete(name),
    async open(name){
      if(!stores.has(name))stores.set(name,new Map())
      const items=stores.get(name)
      return {
        async addAll(requests){
          for(const req of requests){
            const filename=new URL(req.url).pathname.slice(new URL(scope).pathname.length)
            const data=readFileSync(join(dir,filename.endsWith('/')||!filename?filename+'index.html':filename))
            if(req.integrity && req.integrity!=='sha256-'+createHash('sha256').update(data).digest('base64'))throw Error('integrity')
            items.set(req.url,data)
          }
        },
        async match(req){const key=req.url||req.href; if(items.has(key))return new Response(items.get(key))}
      }
    }
  }
  mkdirSync(join(dir,'premium'))
  mkdirSync(join(dir,'pwa/icons'),{recursive:true})
  for(const name of ['manifest.webmanifest','pwa/install.js','pwa/icons/icon-192.png','pwa/icons/icon-512.png'])copyFileSync(name,join(dir,name))
  const refreshed=[]
  function build(tag){
    copyFileSync('premium-godot/portal.html',join(dir,'index.html'))
    copyFileSync('sw.js',join(dir,'sw.js'))
    writeFileSync(join(dir,'premium/index.html'),'<html><head></head><body>Game</body></html>')
    for(const ext of ['wasm','js','pck'])writeFileSync(join(dir,'premium/index.'+ext),tag)
    execFileSync('python3',['packaging/stamp_pages.py',dir])
    const info=JSON.parse(readFileSync(join(dir,'version.json')))
    assert.equal(info.version,'0.99.1')
    assert.equal(info.stage,'release-candidate')
    assert.equal(info.gold,false)
    const events={}
    const self={registration:{scope},clients:{claim(){},matchAll:async()=>["","premium/"].map(path=>({url:url(path),navigate:async value=>refreshed.push(value)}))},skipWaiting(){},addEventListener:(k,fn)=>events[k]=fn}
    vm.runInNewContext(readFileSync(join(dir,'sw.js'),'utf8'),{caches,self,URL,Request,fetch:()=>Promise.reject(Error('offline'))})
    return {
      id:info.build,
      run(event){let pending;events[event]({waitUntil:p=>pending=p});return pending},
      async get(path){
        let response
        events.fetch({request:new Request(url(path)),waitUntil(){},respondWith:p=>response=p})
        return response && (await response).text()
      }
    }
  }
  return (async()=>{
    const first=build('first')
    await first.run('install');await first.run('activate')
    assert(!stores.has('la-garriga-404-pwa-v1'))
    assert.deepEqual(refreshed,[scope])
    const second=build('second')
    assert.notEqual(first.id,second.id)
    writeFileSync(join(dir,'premium/index.pck'),'stale')
    await assert.rejects(second.run('install'),/integrity/)
    assert.equal(await first.get('premium/index.pck'),'first')
    writeFileSync(join(dir,'premium/index.pck'),'second')
    await second.run('install');await second.run('activate')
    assert.equal(await second.get('premium/index.wasm'),'second')
    assert.equal(await second.get('premium/index.pck'),'second')
    assert.match(await second.get('premium/'),new RegExp(second.id))
    assert.deepEqual([...stores.keys()],['another-project','la-garriga-404-pwa-'+second.id])
    assert.equal(await second.get('../other-app/'),undefined)
    await assert.rejects(second.get('downloads/Windows.zip'),/offline/)
  })()
})
