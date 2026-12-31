const { chromium } = require('playwright-core')
const fs = require('node:fs')
const path = require('node:path')
;(async()=>{
 const output=process.argv[2]
 const versions=['014','020','021']
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']})
 const report=[]
 try {
  for(const version of versions){
   const context=await browser.newContext({hasTouch:true,viewport:{width:1280,height:720},serviceWorkers:'block'})
   const page=await context.newPage()
   const cdp=await context.newCDPSession(page)
   await cdp.send('Network.enable')
   await cdp.send('Network.emulateNetworkConditions',{offline:false,latency:40,downloadThroughput:2500000,uploadThroughput:1250000})
   const url='http://127.0.0.1:8775/'+version+'/index.html'
   for(const run of ['cold','warm']){
    const t=Date.now()
    const ready=page.waitForEvent('console',{predicate:m=>m.text().includes('LG404_READY'),timeout:180000})
    await page.goto(url,{waitUntil:'domcontentloaded'})
    await ready
    const readyMs=Date.now()-t
    if(run==='cold')await page.screenshot({path:path.join(output,version+'-menu.png')})
    const play=page.waitForEvent('console',{predicate:m=>m.text().includes('LG404_PLAY'),timeout:60000})
    await page.touchscreen.tap(180,198)
    await play
    await page.waitForTimeout(1400)
    if(run==='cold')await page.screenshot({path:path.join(output,version+'-play.png')})
    const data=await page.evaluate(async()=>{
      const frameMs=[]
      await new Promise(resolve=>{
       let last=performance.now(),start=last
       const tick=now=>{frameMs.push(now-last);last=now;if(now-start<3000)requestAnimationFrame(tick);else resolve()}
       requestAnimationFrame(tick)
      })
      const sorted=frameMs.sort((a,b)=>a-b)
      return {resources:performance.getEntriesByType('resource').map(e=>({name:new URL(e.name).pathname,transferBytes:e.transferSize,encodedBytes:e.encodedBodySize,decodedBytes:e.decodedBodySize,durationMs:e.duration})),rafP95Ms:sorted[Math.floor(sorted.length*.95)],rafFps:1000*frameMs.length/frameMs.reduce((a,b)=>a+b,0)}
    })
    report.push({version,run,readyMs,...data})
    fs.writeFileSync(path.join(output,'browser-report.json'),JSON.stringify(report,null,2))
   }
   await context.close()
  }
  const pair=version=>report.filter(r=>r.version===version)
  const heavy=run=>run.resources.filter(r=>/index\.(wasm|pck)$/.test(r.name))
  const baseline=pair('020')[0], candidate=pair('021')[0]
  if(heavy(candidate).reduce((n,r)=>n+r.encodedBytes,0)>heavy(baseline).reduce((n,r)=>n+r.encodedBytes,0)*1.01)throw Error('WASM/PCK size regression > 1%')
  for(const version of versions){
   const warm=pair(version)[1]
   if(heavy(warm).length!==2)throw Error('Missing WASM/PCK measurements: '+version)
   console.log('LG404_HTTP_WARM',version,heavy(warm).every(r=>r.transferBytes===0)?'hit':'miss')
  }
  console.log('LG404_COMPARE_SIZES_OK')
 } finally {await browser.close()}
})().catch(err=>{console.error(err);process.exit(1)})
