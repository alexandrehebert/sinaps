// Run with tools/web --serve and Playwright on NODE_PATH.
const {chromium} = require("playwright")
const path = require("node:path")
const assert = require("node:assert/strict")
// Compare the settled loader with the first unobscured game frame. Allow
// antialiasing differences along glyph edges, but catch shifted letters.
async function compareTitle(page, before, after) {
  const difference = await page.evaluate(async images => {
    const pixels = await Promise.all(images.map(async src => {
      const img = new Image()
      img.src = "data:image/png;base64," + src
      await img.decode()
      const canvas = document.createElement("canvas")
      canvas.width = img.width
      canvas.height = img.height
      const ctx = canvas.getContext("2d")
      ctx.drawImage(img,0,0)
      return ctx.getImageData(0,0,img.width,img.height).data
    }))
    let ink=0, delta=0
    for(let i=0;i<pixels[0].length;i+=4){
      ink += Math.max(0,pixels[1][i]-20)
      delta += Math.abs(pixels[1][i]-pixels[0][i])
    }
    return delta/ink
  },[before,after].map(buffer=>buffer.toString("base64")))
  console.log("Title difference",difference)
  assert.ok(difference < .15,"Loader and Home lettering must align")
}

async function run() {
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM,headless:true,args:process.platform==="darwin"?["--use-angle=metal"]:[]})
  try {
    for(const [width,height,reduced] of [[390,844,false],[740,320,false],[1100,800,false],[390,844,true],[390,390,false]]) {
      const page = await browser.newPage({viewport:{width,height},hasTouch:true,reducedMotion:reduced?"reduce":"no-preference"})
      const errors = []
      page.on("pageerror",e=>errors.push(e.message))
      page.on("console",m=>{if(m.type()==="error")errors.push(m.text().slice(0,180))})
      const snap = name=>page.screenshot({path:path.join(__dirname,"../build/review/transition-"+width+"-"+name+".png")})
      await page.addInitScript(()=>{
        window.animations = []
        const animate = Element.prototype.animate
        Element.prototype.animate = function(...args){
          const a = animate.apply(this,args)
          if(this.closest("#status")){
            a.pause()
            window.animations.push(a)
          }
          return a
        }
      })
      await page.goto(process.argv[2]||"http://127.0.0.1:8147/")
      await page.waitForFunction(()=>animations.some(a=>a.effect.target.id==="status")||!document.querySelector("#status"))
      const moves = await page.evaluate(()=>animations.some(a=>a.effect.target.matches(".mark")))
      assert.equal(moves,!reduced && width!==height)
      let clip, title
      if(moves){
        const frames=[]
        for(const ms of [0,130,270,400,540,630]){
          frames.push(await page.evaluate(async ms=>{
            for(const a of animations)a.currentTime=ms
            await new Promise(requestAnimationFrame)
            const r=document.querySelector(".mark").getBoundingClientRect()
            return [r.x+r.width/2,r.y+r.height/2,r.height]
          },ms))
          if(ms===540){
            clip=await page.locator("h1").boundingBox()
            title=await page.screenshot({clip})
          }
          await snap(ms)
        }
        for(let j=0;j<3;j++){
          const direction=Math.sign(frames.at(-1)[j]-frames[0][j])
          for(let i=1;i<frames.length;i++)assert.ok((frames[i][j]-frames[i-1][j])*direction>=-.1)
        }
        console.log(width,height,frames.map(f=>f.map(Math.round)))
      }
      await page.evaluate(()=>animations.forEach(a=>a.finish()))
      await page.locator("#canvas:not([inert])").waitFor()
      await page.waitForTimeout(150)
      if(moves){
        await snap("home")
        await compareTitle(page,title,await page.screenshot({clip}))
      }
      if(moves && width===1100){
        assert.equal(await page.evaluate(()=>animations.some(a=>a.effect.target.matches(".biome-sky"))),false)
        await page.keyboard.press("Enter")
        await page.waitForTimeout(1500)
        await page.reload()
        await page.waitForFunction(()=>animations.some(a=>a.effect.target.id==="status"))
        for(const ms of [0,230,460]){
          const [sky,snake,offset,cover] = await page.evaluate(async ms=>{
            for(const animation of animations)animation.currentTime=ms
            await new Promise(requestAnimationFrame)
            const [a,b]=document.querySelectorAll(".mark")
            const r=a.getBoundingClientRect(), s=b.getBoundingClientRect()
            const opacity=el=>Number(getComputedStyle(el).opacity)
            return [opacity(document.querySelector(".biome-sky")),opacity(b),
              Math.hypot(r.x-s.x,r.y-s.y,r.width-s.width),opacity(document.querySelector("#status"))]
          },ms)
          assert.ok(Math.abs(sky-ms/460)<.01 && sky===snake,"Sky and snake blend during travel")
          assert.ok(offset<.1 && cover===1,"Keep silhouettes aligned before revealing Home")
          await snap("saved-"+ms)
        }
        await page.evaluate(()=>animations.forEach(a=>a.finish()))
        await page.locator("#canvas:not([inert])").waitFor()
        await snap("saved-home")
      }
      if(moves && width===390){
        await page.reload()
        await page.waitForFunction(()=>animations.some(a=>a.effect.target.id==="status"))
        await page.evaluate(()=>animations.forEach(a=>a.currentTime=270))
        await page.setViewportSize({width:844,height:390})
        await page.locator("#canvas:not([inert])").waitFor({timeout:3000})
        await page.waitForTimeout(250)
        await snap("rotated")
      }
      assert.deepEqual(errors,[])
      await page.close()
    }
  }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
