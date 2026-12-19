// Run against the exported game with tools/web --serve and Playwright on NODE_PATH.
const { chromium } = require("playwright")
const assert = require("node:assert/strict")

async function run() {
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM, args:["--enable-unsafe-swiftshader"]})
  try {
    const page = await browser.newPage({viewport:{width:390,height:770},isMobile:true,hasTouch:true})
    const errors = []
    page.on("pageerror", e => errors.push(e.message))
    const game = process.argv[2] || "http://127.0.0.1:8147/"
    const previous = game + "index.release.json"
    const expect = async path => {
      await page.waitForFunction(p => history.state?.sinaps === p, path, {timeout:5000})
      await page.waitForTimeout(350)
      assert.equal(page.url(), game)
      console.log(path)
    }
    const tap = async (x,y,path) => {
      await page.touchscreen.tap(x,y)
      await expect(path)
    }
    const back = async path => {
      await page.goBack()
      await expect(path)
    }
    await page.goto(previous)
    await page.goto(game)
    await page.locator("#canvas:not([inert])").waitFor({timeout:60000})
    await expect("home")
    await tap(280,700,"home/settings")
    await back("home")
    await tap(195,513,"home/run/play")
    const length = await page.evaluate(() => history.length)
    await back("home/run")
    await tap(195,356,"home/run/settings")
    await tap(195,458,"home/run/settings/language")
    await back("home/run/settings")
    await back("home/run")
    await back("home")
    await page.goForward()
    await expect("home/run")
    await tap(195,458,"home/run/play")
    await tap(353,37,"home/run")
    await tap(195,458,"home/run/play")
    assert.equal(await page.evaluate(() => history.length),length)
    await back("home/run")
    await tap(72,306,"home/run/levels")
    await back("home/run")
    await tap(120,407,"home")
    await page.goBack()
    assert.equal(page.url(),previous)
    assert.deepEqual(errors,[])
    console.log("Browser navigation passed")
  } finally { await browser.close() }
}
run().catch(e => {console.error(e); process.exitCode = 1})
