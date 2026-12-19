// Run with tools/web --serve. The keyboard layout is independent of UI language.
const {chromium} = require("playwright")
const path = require("node:path")
const assert = require("node:assert/strict")
// Sample the rendered mascot, including its rim and reflected light. Testing
// only the shader uniforms missed the original cyan fringe on Forest.
async function checkPalette(page, biome) {
  const image = await page.screenshot({clip:{x:130,y:160,width:380,height:420}})
  const counts = await page.evaluate(async png=>{
    const img = new Image()
    img.src = "data:image/png;base64,"+png
    await img.decode()
    const canvas = document.createElement("canvas")
    canvas.width = img.width
    canvas.height = img.height
    const ctx = canvas.getContext("2d")
    ctx.drawImage(img,0,0)
    const pixels = ctx.getImageData(0,0,img.width,img.height).data
    let cyan=0, coilCyan=0, gold=0, peach=0, sage=0, pink=0, ice=0
    for(let i=0;i<pixels.length;i+=4) {
      const r=pixels[i], g=pixels[i+1], b=pixels[i+2]
      if(g>130 && b>130 && Math.min(g,b)-r>40) {
        cyan++
        // Reef water is cyan. Check the snake separately from the gaps between coils.
        const x=(i/4)%canvas.width, y=Math.floor(i/4/canvas.width)
        if((x>=80 && x<260 && y>=204 && y<236) ||
           (x>=70 && x<275 && y>=330 && y<376) ||
           (x>=235 && x<330 && y>=42 && y<115)) coilCyan++
      }
      if(b>215 && b-r>45 && b-g>15) ice++
      if(g>150 && g-r>7 && g-b>32) sage++
      if(r>175 && b>140 && r-g>35) pink++
      if(r>180 && g>110 && r-b>60) gold++
      if(r>190 && r-g>45 && g-b>10 && g-b<45) peach++
    }
    return {cyan,coilCyan,gold,peach,sage,pink,ice}
  },image.toString("base64"))
  console.log(biome, counts)
  if(biome==="neutral") {
    assert.ok(counts.sage>3000 && !counts.cyan && !counts.pink,"Expected a sage mascot")
    return
  }
  assert.ok(counts[biome]>3000,"Missing mascot color "+biome)
  if(biome==="pink"){
    assert.ok(counts.cyan>0,"Missing cyan reef water")
    assert.equal(counts.coilCyan,0,"Unexpected cyan lighting on the reef snake")
  } else if(biome!=="cyan" && biome!=="ice") assert.equal(counts.cyan,0,"Unexpected cyan lighting on "+biome)
}

// Use an isolated browser save to exercise the palettes behind progression.
async function unlockCampaigns(page) {
  const catalog = require("node:fs").readFileSync(path.join(__dirname,"../levels/catalog.gd"),"utf8")
  const titles = Array.from(catalog.matchAll(/"title": "([^"]+)"/g),m=>m[1])
  await page.evaluate(titles=>new Promise((resolve,reject)=>{
    const request = indexedDB.open("/userfs")
    request.onerror = ()=>reject(request.error)
    request.onsuccess = ()=>{
      const db = request.result
      const tx = db.transaction("FILE_DATA","readwrite")
      const contents = new TextEncoder().encode("[player]\ncomplete="+JSON.stringify(titles)+"\n")
      tx.objectStore("FILE_DATA").put({timestamp:new Date(),mode:0o100644,contents},"/userfs/Godot/app_userdata/SINAPS Golf/golf.cfg")
      tx.oncomplete = ()=>{db.close();resolve()}
      tx.onabort = ()=>reject(tx.error)
    }
  }),titles)
  await page.reload()
  await page.locator("#canvas:not([inert])").waitFor({timeout:60000})
  await page.waitForTimeout(650)
}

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
        await checkPalette(page,"neutral")
        await page.keyboard.press("ArrowRight")
        await delay(550)
        await page.keyboard.press("ArrowRight")
        await delay(550)
        await checkPalette(page,"peach") // Forest is locked.
        await page.keyboard.press("Escape")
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
        await page.keyboard.press("Enter")
        await page.keyboard.press("Enter")
        await z()
        await snap("up")
        await page.keyboard.press("Escape")
        await delay(200)
        await page.mouse.click(475,422)
        await snap("return")
        await delay(1500)
        await page.reload()
        await page.locator("#canvas:not([inert])").waitFor()
        await delay(700)
        await checkPalette(page,"peach")
        await unlockCampaigns(page)
        await page.keyboard.press("ArrowRight")
        await delay(550)
        for(const color of ["peach","gold","cyan","pink","ice"]){
          await checkPalette(page,color)
          await page.keyboard.press("ArrowRight")
          await delay(550)
        }
      }
      await page.close()
    }
    assert.deepEqual(errors,[])
  } finally {await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
