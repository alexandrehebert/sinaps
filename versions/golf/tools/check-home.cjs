// Run with tools/web --serve. The keyboard layout is independent of UI language.
const {chromium} = require("playwright")
const path = require("node:path")
const assert = require("node:assert/strict")
async function run() {
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM,headless:true,args:process.platform==="darwin"?["--use-angle=metal"]:[]})
  try {
    const errors = []
    for(const layout of ["azerty","denied","qwerty"]) {
      const page = await browser.newPage({viewport:{width:1100,height:800},locale:layout==="qwerty"?"fr-FR":"en-US"})
      page.on("pageerror",e=>errors.push(e.message))
      page.on("console",m=>{if(m.type()==="error") errors.push(m.text().slice(0,180))})
      await page.addInitScript(layout=>{
        Object.defineProperty(navigator,"keyboard",{value:{getLayoutMap:async()=>{
          if(layout==="denied") throw Error("Unavailable")
          return new Map(["KeyW","KeyA","KeyS","KeyD"].map((k,i)=>[k,(layout==="azerty"?"zqsd":"wasd")[i]]))
        }}})
      },layout)
      const delay = ms=>page.waitForTimeout(ms)
      const snap = async name=>{
        await delay(250)
        await page.screenshot({path:path.join(__dirname,"../build/review/home-"+name+".png")})
      }
      await page.goto(process.argv[2]||"http://127.0.0.1:8147/")
      await page.locator("#canvas:not([inert])").waitFor()
      await delay(650)
      if(layout==="azerty"){
        await snap("desktop")
        for(const [width,height] of [[390,844],[740,320],[390,390],[1100,800]]){
          await page.setViewportSize({width,height})
          await snap(width+"x"+height)
        }
      }
      const cdp=await page.context().newCDPSession(page)
      const z=async()=>{
        for(const type of ["keyDown","keyUp"]) await cdp.send("Input.dispatchKeyEvent",{type,key:"z",code:"KeyW",windowsVirtualKeyCode:90})
      }
      if(layout==="denied") {await z(); await page.keyboard.press("ArrowDown")}
      await page.keyboard.press("Enter")
      await snap(layout)
      if(layout==="azerty"){
        await z()
        await snap("up")
        await page.keyboard.press("Escape")
        await delay(200)
        await page.mouse.click(450,245)
        await snap("return")
      }
      await page.close()
    }
    assert.deepEqual(errors,[])
  } finally {await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
