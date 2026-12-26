import test from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
import {dirname,resolve} from 'node:path'
import {fileURLToPath} from 'node:url'

const root=resolve(dirname(fileURLToPath(import.meta.url)),'..')
const file=async path=>readFile(resolve(root,path),'utf8')

test('PWA manifest is scoped to the GitHub Pages project and starts the Godot game',async()=>{
  const manifest=JSON.parse(await file('manifest.webmanifest'))
  const origin='https://example.test/La-Garriga-404/'
  const scope=new URL(manifest.scope,origin)
  const start=new URL(manifest.start_url,origin)
  assert.equal(manifest.display,'standalone')
  assert.equal(manifest.orientation,'landscape')
  assert.equal(start.pathname,'/La-Garriga-404/premium/')
  assert.equal(start.origin,scope.origin)
  assert.ok(start.pathname.startsWith(scope.pathname))
  assert.deepEqual(manifest.icons.map(icon=>icon.sizes),['192x192','512x512'])
})

test('PWA icons match their declared PNG dimensions',async()=>{
  const manifest=JSON.parse(await file('manifest.webmanifest'))
  for(const icon of manifest.icons){
    const data=await readFile(resolve(root,icon.src))
    assert.equal(data.toString('ascii',1,4),'PNG')
    const [width,height]=icon.sizes.split('x').map(Number)
    assert.equal(data.readUInt32BE(16),width)
    assert.equal(data.readUInt32BE(20),height)
  }
})

test('portal and exported Godot page expose install metadata and register the service worker',async()=>{
  const portal=await file('premium-godot/portal.html')
  const install=await file('pwa/install.js')
  const patch=await file('pwa/patch_export.py')
  const exportScript=await file('premium-godot/export.sh')
  assert.match(portal,/rel="manifest" href="\.\/manifest\.webmanifest"/)
  assert.match(portal,/id="install-app"/)
  assert.match(portal,/id="install-help"/)
  assert.match(install,/beforeinstallprompt/)
  assert.match(install,/navigator\.serviceWorker\.register/)
  assert.match(install,/Compartir → Añadir a pantalla de inicio/)
  assert.match(patch,/\.\.\/manifest\.webmanifest/)
  assert.match(exportScript,/pwa\/patch_export\.py/)
  assert.match(exportScript,/cp -R \"\$root\/pwa\/\.\"/)
})

test('service worker caches the install shell and successful game downloads',async()=>{
  const worker=await file('sw.js')
  assert.match(worker,/event\.waitUntil\(/)
  assert.match(worker,/cache\.addAll\(SHELL\)/)
  assert.match(worker,/\.\/premium\//)
  assert.match(worker,/cache\.put\(request, response\.clone\(\)\)/)
  assert.match(worker,/request\.mode === "navigate"/)
})
