// Run with tools/web --serve and Playwright on NODE_PATH.
const {chromium} = require("playwright")
const path = require("node:path")
const assert = require("node:assert/strict")
async function run() {
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM,headless:true,args:process.platform==="darwin"?["--use-angle=metal"]:[]})
  try {
    const page = await browser.newPage({viewport:{width:390,height:844},locale:"fr-CA",hasTouch:true})
    const errors = []
    page.on("pageerror",e=>errors.push(e.message))
    page.on("console",m=>{if(m.type()==="error") errors.push(m.text().slice(0,180))})
    const delay = ms=>page.waitForTimeout(ms)
    const snap = async name=>{
      await delay(220)
      await page.screenshot({path:path.join(__dirname,"../build/review/lang-"+name+".png")})
    }
    const tap = async(x,y)=>{await page.touchscreen.tap(x,y); await delay(180)}
    const ready = async()=>{
      await page.locator("#canvas:not([inert])").waitFor()
      await delay(650)
    }
    await page.route("**/index.release.json*",async route=>{
      await delay(400)
      await route.continue()
    })
    await page.goto(process.argv[2]||"http://127.0.0.1:8147/")
    assert.equal(await page.locator("progress").getAttribute("aria-label"),"Téléchargement du jeu")
    await ready()
    assert.equal(await page.locator("html").getAttribute("lang"),"fr")
    await snap("home-fr")
    await tap(191,510)
    await snap("fr")
    await tap(353,37)
    await snap("pause")
    await tap(190,393)
    await snap("settings")
    await tap(190,495)
    await snap("picker")
    for(const [i,code] of ["en","fr","it","de","es","pt_BR","pl","ru","tr","ja","ko","zh_CN"].entries()){
      if(i) { await page.keyboard.press("l"); await delay(180) }
      await tap(i%2?285:105,306+54*Math.floor(i/2))
      assert.equal(await page.evaluate(()=>localStorage.getItem("sinaps.locale")),code)
      if(!i) await tap(195,546)
      await tap(195,495)
      await snap(code)
    }
    await delay(850)
    await page.reload()
    assert.equal(await page.locator("html").getAttribute("lang"),"zh-CN")
    await ready()
    assert.equal(await page.locator("html").getAttribute("lang"),"zh-CN")
    await page.keyboard.press("Enter")
    await snap("saved")
    await tap(253,37)
    await snap("levels")
    await page.keyboard.press("l")
    await delay(250)
    await tap(190,250)
    await tap(190,495)
    assert.equal(await page.locator("html").getAttribute("lang"),"fr")
    await page.keyboard.press("m")
    await snap("modes")
    await tap(190,455)
    await snap("classic")
    await page.setViewportSize({width:740,height:320})
    await page.keyboard.press("l")
    await snap("compact")
    assert.deepEqual(errors,[])
    console.log("12 locale selections, reload and automatic language passed")
  } finally { await browser.close() }
}
run().catch(e=>{console.error(e);process.exitCode=1})
