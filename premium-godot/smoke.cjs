const { chromium } = require('playwright-core')
;(async()=>{
 const browser=await chromium.launch({...(process.env.CHROMIUM ? {executablePath:process.env.CHROMIUM} : {channel:'chrome'}),headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']})
 try {
  const page=await browser.newPage({hasTouch:true,viewport:{width:1280,height:720}})
  const errors=[]
  page.on('pageerror',e=>errors.push(e.message))
  page.on('console',m=>{if(m.type()==='error')errors.push(m.text()); if(['warning','error'].includes(m.type())||m.text().includes('LG404_'))console.log(m.text().slice(0,200))})
  const signal=(name)=>page.waitForEvent('console',{predicate:m=>m.text().includes(name),timeout:120000})
  const portalStarted=Date.now()
  await page.goto('http://127.0.0.1:8774/')
  const pwa=await page.evaluate(async()=>{
   const link=document.querySelector('link[rel="manifest"]')
   const manifest=await (await fetch(link.href)).json()
   const registration=await navigator.serviceWorker.ready
   const info=await (await fetch("./version.json",{cache:"no-store"})).json()
   if(info.build!==document.querySelector('meta[name="lg404-build"]').content || info.version!=="0.21.0")throw Error("Release mismatch")
   return {name:manifest.short_name,start:manifest.start_url,scope:registration.scope,active:!!registration.active,button:!!document.querySelector('#install-app')}
  })
  if(pwa.name!=='La Garriga 404'||pwa.start!=='./premium/'||!pwa.active||!pwa.button||!pwa.scope.endsWith('/'))throw Error('PWA install setup failed: '+JSON.stringify(pwa))
  console.log('LG404_PWA_READY')
  const portalCacheMs=Date.now()-portalStarted
  const bootStarted=Date.now()
  await Promise.all([signal('LG404_READY'),page.locator('a[href="premium/"]').click()])
  const bootMs=Date.now()-bootStarted
  const resources=await page.evaluate(()=>performance.getEntriesByType('resource').map(e=>({path:new URL(e.name).pathname,transferBytes:e.transferSize,encodedBytes:e.encodedBodySize,durationMs:e.duration})))
  await page.locator('#canvas').waitFor({state:'visible', timeout:120000})
  const gamePwa=await page.evaluate(()=>({manifest:document.querySelector('link[rel="manifest"]')?.href,controller:navigator.serviceWorker.controller?.scriptURL}))
  if(!gamePwa.manifest?.endsWith('/manifest.webmanifest')||!gamePwa.controller)throw Error('Godot page is not controlled by the installable app: '+JSON.stringify(gamePwa))
  await page.screenshot({path:"menu.png",timeout:100000})
  await Promise.all([signal('LG404_PLAY'),page.touchscreen.tap(180,198)])
  await page.waitForTimeout(1400)
  await page.screenshot({path:"play.png",timeout:100000})
  console.log("LG404_MENU_PLAY")
  await Promise.all([signal('LG404_PHONE'),page.touchscreen.tap(1220,394)])
  console.log("LG404_TOUCH_PHONE")
  await page.waitForFunction(async()=>{
   const build=document.querySelector('meta[name="lg404-build"]').content
   const name='la-garriga-404-pwa-'+build
   if(!await caches.has(name))return false
   const cache=await caches.open(name)
   return !!await cache.match(new URL('index.pck',location.href))&&!!await cache.match(new URL('index.wasm',location.href))
  },null,{timeout:60000})
  await page.context().setOffline(true)
  const offlineStarted=Date.now()
  const offlineBoot=signal('LG404_READY')
  await page.reload({waitUntil:'domcontentloaded'})
  await offlineBoot
  console.log('LG404_PWA_OFFLINE')
  require('node:fs').writeFileSync('pwa-performance.json',JSON.stringify({portalCacheMs,bootMs,offlineBootMs:Date.now()-offlineStarted,resources},null,2))
  if(errors.length)throw Error(errors.join('\n'))
  console.log('LG404_WEB_READY')
 } finally {await browser.close()}
})().catch(err=>{console.error(err);process.exit(1)})
