const { chromium } = require('playwright-core')
;(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']})
 try {
  const page=await browser.newPage({hasTouch:true,viewport:{width:1280,height:720}})
  page.on('pageerror',e=>console.error(e.message))
  page.on('console',m=>{if(['warning','error'].includes(m.type()))console.log(m.text().slice(0,200))})
  const ready=page.waitForEvent('console',{predicate:m=>m.text().includes('LG404_READY'),timeout:120000})
  await page.goto('http://127.0.0.1:8774/')
  await page.locator('a[href="premium/"]').click()
  await ready
  await page.locator('canvas').first().waitFor({state:'visible'})
  const play=page.waitForEvent("console",{predicate:m=>m.text().includes("LG404_PLAY"),timeout:85000})
  await page.screenshot({path:"menu.png"})
  await page.touchscreen.tap(180,198)
  await play
  await page.waitForTimeout(1400)
  await page.screenshot({path:"play.png",timeout:60000})
  console.log("LG404_MENU_PLAY")
  const phone=page.waitForEvent("console",{predicate:m=>m.text().includes("LG404_PHONE"),timeout:60000})
  await page.touchscreen.tap(1220,394)
  await phone
  console.log("LG404_TOUCH_PHONE")
  console.log('LG404_WEB_READY')
 } finally {await browser.close()}
})().catch(err=>{console.error(err);process.exit(1)})
