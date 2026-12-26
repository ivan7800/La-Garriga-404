// Run with the same local portal and playwright-core as premium-godot/smoke.cjs.
const { chromium } = require('playwright-core')
;(async () => {
  const browser = await chromium.launch({
    ...(process.env.CHROMIUM ? {executablePath:process.env.CHROMIUM} : {channel:'chrome'}),
    headless:true, args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']
  })
  try {
    const page = await browser.newPage({hasTouch:true,viewport:{width:1280,height:720}})
    const errors = []
    page.on('pageerror', e => errors.push(e.message))
    page.on('console', m => {
      if (m.type() === 'error' || /ERROR:|FAIL:/.test(m.text())) errors.push(m.text())
      if (m.text().includes('LG404_')) console.log(m.text().slice(0,200))
    })
    const signal = name => page.waitForEvent('console',{predicate:m=>m.text().includes(name),timeout:150000})
    await page.goto('http://127.0.0.1:8774/')
    await Promise.all([signal('LG404_READY'),page.locator('a[href="premium/"]').click()])
    await page.locator('#canvas').waitFor({state:'visible', timeout:120000})
    await Promise.all([signal('LG404_PILOT_BOOT'),page.touchscreen.tap(565,198)])
    await page.waitForTimeout(2000)
    await page.screenshot({path:'web-race.png',timeout:120000})
    await page.touchscreen.tap(257,674)
    await page.waitForTimeout(1600)
    await page.screenshot({path:'web-chase.png',timeout:120000})
    await Promise.all([signal('LG404_READY'),page.touchscreen.tap(893,674)])
    if (errors.length) throw Error(errors.join('\n'))
    console.log('LG404_WEB_RETURN')
  } finally { await browser.close() }
})().catch(err=>{console.error(err);process.exit(1)})
