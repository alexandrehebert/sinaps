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
    await tap(255,386,"home") // Locked Forest leaves Campaign playable.
    await tap(348,386,"home") // Browse Circuit and Reef without selecting.
    await tap(348,386,"home") // Glacier
    await tap(195,386,"home") // Still locked.
    await tap(195,650,"home") // Battle is a preview only.
    await tap(280,700,"home/settings")
    await back("home")
    await tap(195,465,"home/run") // Tutorial.
    await back("home")
    await page.goForward()
    await expect("home/run")
    await tap(195,722,"home/run") // Acknowledge the fruit lesson.
    await back("home") // Ready goes straight Home.
    await tap(195,465,"home/run")
    await tap(353,37,"home") // Header Home.
    await tap(195,465,"home/run")
    await tap(195,722,"home/run/play") // Confirm the board preview.
    // An OS Back swipe sends a press and possibly a drag before cancellation.
    // The steering instruction stays visible until a valid swipe starts play.
    const cdp = await page.context().newCDPSession(page)
    const touch = (type,touchPoints) => cdp.send("Input.dispatchTouchEvent",{type,touchPoints})
    const instruction = async () => {
      await page.waitForTimeout(200)
      return page.screenshot({clip:{x:90,y:632,width:210,height:30}})
    }
    const idle = await instruction()
    for(const x of [4,386]) {
      await touch("touchStart",[{x,y:600}])
      assert.ok(idle.equals(await instruction()),"edge press started play")
      await touch("touchMove",[{x:140,y:600}])
      assert.ok(idle.equals(await instruction()),"edge swipe started play")
      await touch("touchCancel",[])
    }
    await touch("touchStart",[{x:100,y:260}])
    await touch("touchMove",[{x:127,y:262}])
    assert.ok(!idle.equals(await instruction()),"short swipe above the midpoint should start play")
    await touch("touchEnd",[])
    assert.ok(!idle.equals(await instruction()),"release should keep the snake moving")
    const length = await page.evaluate(() => history.length)
    await back("home/run")
    await tap(195,356,"home/run/settings")
    await touch("touchStart",[{x:195,y:540}])
    await touch("touchMove",[{x:195,y:420}])
    await touch("touchEnd",[])
    await page.waitForTimeout(350)
    await tap(195,640,"home/run/settings/language")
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
    await tap(344,306,"home/run/levels")
    await back("home/run")
    await tap(120,407,"home")
    await page.goBack()
    assert.equal(page.url(),previous)
    assert.deepEqual(errors,[])
    console.log("Browser navigation passed")
  } finally { await browser.close() }
}
run().catch(e => {console.error(e); process.exitCode = 1})
