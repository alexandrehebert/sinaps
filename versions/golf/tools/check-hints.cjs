// Run alongside tools/web --serve with Playwright on NODE_PATH.
const {chromium} = require("playwright")
const path = require("node:path")
const assert = require("node:assert/strict")

async function run() {
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM,headless:true,args:process.platform==="darwin"?["--use-angle=metal"]:[]})
  try {
    const page = await browser.newPage({viewport:{width:390,height:844},hasTouch:true})
    const errors = []
    page.on("pageerror",e=>errors.push(e.message))
    page.on("console",m=>{if(m.type()==="error") errors.push(m.text().slice(0,180))})
    await page.goto(process.argv[2]||"http://127.0.0.1:8147/")
    await page.locator("#canvas:not([inert])").waitFor()
    await page.waitForTimeout(800)
    const key = k=>page.keyboard.press(k)
    const snap = async name=>{
      await page.waitForTimeout(200)
      await page.screenshot({path:path.join(__dirname,"../build/review/hint-"+name+".png"),clip:{x:0,y:56,width:390,height:582}})
    }
    await page.touchscreen.tap(190,505)
    await key("F2")
    await key("Tab")
    for(let level=1;level<=12;level++){
      if(level>1) await key("]")
      await snap(level)
      const samples = {1:[3,8],7:[2],10:[11,16],11:[9],12:[3,14,19]}[level]
      if(!samples) continue
      await key("F8")
      await key("Space")
      for(let tick=1;tick<=samples.at(-1);tick++){
        await key(".")
        if(samples.includes(tick)) await snap(level+"-"+tick)
      }
    }
    assert.deepEqual(errors,[])
    console.log("Captured 12 campaign openings and 9 objective transitions")
  } finally {await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
