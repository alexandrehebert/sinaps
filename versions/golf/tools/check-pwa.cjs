// Run after tools/web with Playwright on NODE_PATH.
const {chromium} = require("playwright")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const http = require("node:http")
const path = require("node:path")
const {once} = require("node:events")
const root = path.resolve(__dirname,"../build/web")
const review = path.resolve(root,"../review")
const types = {html:"text/html",js:"application/javascript",webmanifest:"application/manifest+json",
  json:"application/json",wasm:"application/wasm",png:"image/png",jpg:"image/jpeg"}
let update = ""
const server = http.createServer((req,res)=>{
  const url = new URL(req.url,"http://localhost")
  if(url.pathname === "/observer") return res.end("<title>Cache observer</title>")
  const name = url.pathname.slice("/sinaps/".length) || "index.html"
  const file = path.join(root,name)
  if(!url.pathname.startsWith("/sinaps/") || !/^index[.\w-]+$/.test(name) || !fs.existsSync(file))
    return res.writeHead(404).end()
  res.setHeader("Content-Type",types[name.split(".").pop()] || "application/octet-stream")
  if(name === "index.sw.js" && update) {
    console.log("Serving",update)
    let worker = fs.readFileSync(file,"utf8").replace("version = prefix +", 'version = prefix + "'+update+'" +')
    if(update === "broken") worker = worker.replace('"index.html":','"index.missing":')
    return res.end(worker)
  }
  fs.createReadStream(file).pipe(res)
})

async function run(){
  fs.mkdirSync(review,{recursive:true})
  const context = await chromium.launchPersistentContext("",{
    executablePath:process.env.CHROMIUM,args:["--enable-unsafe-swiftshader"],
    viewport:{width:390,height:770},hasTouch:true,isMobile:true,locale:"fr-FR"
  })
  try {
    server.listen(0,"127.0.0.1")
    await once(server,"listening")
    const url = "http://127.0.0.1:"+server.address().port+"/sinaps/"
    const page = await context.newPage()
    const errors = []
    page.on("pageerror",e=>errors.push(e.message))
    page.on("console",msg=>{if(msg.type()==="error") console.log(msg.text().slice(0,180))})
    const cdp = await context.newCDPSession(page)
    await cdp.send("Page.enable")
    const ready = () => page.locator("#canvas:not([inert])").waitFor({timeout:60000})
    await page.goto(url)
    await ready()
    await page.waitForFunction(()=>navigator.serviceWorker.controller)
    assert.equal(await page.evaluate(async()=> (await navigator.serviceWorker.ready).scope),url)
    const manifest = await cdp.send("Page.getAppManifest")
    assert.deepEqual(manifest.errors,[])
    assert.equal(new URL(JSON.parse(manifest.data).start_url, manifest.url).href,url)
    const {installabilityErrors} = await cdp.send("Page.getInstallabilityErrors")
    console.log("Chromium installability",installabilityErrors)
    assert.deepEqual(installabilityErrors,[])
    const button = page.locator("#install")
    console.log("Browser offered installation:", await button.isVisible())
    // Headless Chromium may withhold the prompt. Exercise its one-use contract.
    await page.evaluate(()=>{
      const e = new Event("beforeinstallprompt",{cancelable:true})
      e.prompt = async()=>{window.prompted = navigator.userActivation.isActive}
      dispatchEvent(e)
    })
    await button.waitFor()
    assert.equal(await button.textContent().then(s=>s.trim()),"Installer")
    await page.screenshot({path:path.join(review,"pwa-home.png")})
    await button.tap()
    assert.equal(await page.evaluate(()=>window.prompted),true)
    assert.ok(await button.isHidden())
    console.log("Install control passed")
    await cdp.send("Network.clearBrowserCache")
    await context.setOffline(true)
    await page.reload()
    await ready()
    await page.touchscreen.tap(195,465)
    await page.waitForFunction(()=>history.state.sinaps === "home/run")
    await page.goBack()
    await page.waitForFunction(()=>history.state.sinaps === "home")
    await page.touchscreen.tap(195,465)
    await page.waitForFunction(()=>history.state.sinaps === "home/run")
    await page.keyboard.press("Enter")
    await page.keyboard.press("Enter")
    await page.waitForFunction(()=>history.state.sinaps === "home/run/play")
    await page.goBack()
    await page.waitForFunction(()=>history.state.sinaps === "home/run")
    await context.setOffline(false)
    console.log("Offline launch, play and Back passed")
    assert.equal(await page.evaluate(()=>history.state.sinaps),"home/run")
    assert.deepEqual(errors,[])
    const probe = await context.newPage()
    await probe.goto(url+"index.release.json")
    const keys = ()=>probe.evaluate(()=>caches.keys())
    await page.close()
    const original = await keys()
    assert.equal(original.length,1)
    console.log("Cached",original)
    for(update of ["broken","next"]){
      const state = await probe.evaluate(async()=>{
        const registration = await navigator.serviceWorker.ready
        const change = new Promise((resolve,reject)=>{
          setTimeout(()=>reject(new Error("No worker transition")),20000)
          registration.onupdatefound=()=>{
            const worker = registration.installing
            worker.onstatechange = ()=>{
              if(["installed","redundant"].includes(worker.state)) resolve(worker.state)
            }
          }
          registration.update().catch(reject)
        })
        return change
      })
      console.log(update,state)
      assert.equal(state,update === "broken" ? "redundant" : "installed")
      if(update === "broken") assert.deepEqual(await keys(),original)
    }
    assert.equal((await keys()).length,2)
    await probe.goto(new URL("/observer",url).href)
    for(let attempt=0;attempt<100;attempt++){
      const active = await keys()
      if(active.length===1 && active[0].includes(":next")) break
      await probe.waitForTimeout(100)
    }
    const remaining = await keys()
    console.log("After closing game tabs",remaining)
    assert.equal(remaining.length,1)
    assert.match(remaining[0],/:next/)
    console.log("Failed update rollback, deferred activation and cleanup passed")
  } finally {
    await context.close()
    server.close()
  }
}
run().catch(e=>{console.error(e);process.exitCode=1})
