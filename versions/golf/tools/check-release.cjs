// Serve the previous HTML once after publication, as a stale cache might.
const {chromium} = require("playwright")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const http = require("node:http")
const path = require("node:path")
const {once} = require("node:events")
const old = path.resolve(process.argv[2] || "build/previous")
const current = path.resolve(__dirname, "../build/web")
const pack = dir => fs.readFileSync(path.join(dir,"index.html"),"utf8").match(/"mainPack":"([^"]+)"/)[1]
assert.notEqual(pack(old),pack(current),"Use two releases with different game packs")
let published = false
const requests = []
const server = http.createServer((req,res)=>{
  const url = new URL(req.url,"http://localhost")
  const file = url.pathname.slice(1) || "index.html"
  if (!/^index[\w.-]+$/.test(file)) return res.writeHead(404).end()
  requests.push(file)
  const stale = file==="index.html" && !url.searchParams.has("release")
  const source = path.join(published && !stale ? current : old,file)
  if (!fs.existsSync(source)) return res.writeHead(404).end()
  const type = {js:"application/javascript",html:"text/html",wasm:"application/wasm",png:"image/png",jpg:"image/jpeg",json:"application/json"}
  res.setHeader("Content-Type",type[file.split(".").pop()] || "application/octet-stream")
  res.setHeader("Cache-Control",file==="index.html" ? "no-cache" : "public,max-age=31536000,immutable")
  const send = ()=>fs.createReadStream(source).pipe(res)
  if (file.endsWith(".wasm")) setTimeout(send,1000)
  else send()
})
async function run(){
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM,headless:true,args:process.platform==="darwin" ? ["--use-angle=metal"] : []})
  try {
    server.listen(0,"127.0.0.1")
    await once(server,"listening")
    // Count page downloads separately from offline precaching, covered by check-pwa.cjs.
    const page = await browser.newPage({serviceWorkers:"block",viewport:{width:1100,height:800}})
    page.on("pageerror",console.error)
    await page.goto("http://127.0.0.1:"+server.address().port+"/")
    await page.locator(".mark:visible").waitFor()
    assert.equal(await page.locator("h1").innerText(),"SINAPS")
    await page.screenshot({path:path.join(current,"../review/loading.png")})
    const ready = ()=>page.locator("#canvas:not([inert])").waitFor()
    await ready()
    assert.ok(requests.includes(pack(old)))
    requests.length = 0
    published = true
    await page.reload({waitUntil:"commit"})
    await page.waitForURL(/release=/)
    await ready()
    assert.equal(await page.title(),"SINAPS")
    assert.deepEqual(requests.filter(f=>f.endsWith(".pck")),[pack(current)])
    assert.ok(requests.filter(f=>f==="index.release.json").length>=2)
    for(const rel of ["icon","apple-touch-icon"]){
      const href = await page.locator('link[rel="'+rel+'"]').getAttribute("href")
      const colors = await page.evaluate(async href=>{
        const img = new Image()
        img.src = href
        await img.decode()
        const ctx = document.createElement("canvas").getContext("2d")
        ctx.drawImage(img,0,0,32,32)
        const pixels = ctx.getImageData(0,0,32,32).data
        let sage=0, olive=0, transparent=0
        for(let i=0;i<pixels.length;i+=4){
          const [r,g,b] = pixels.subarray(i,i+3)
          if(g>160 && g-r>7 && g-b>32) sage++
          if(r===25 && g===31 && b===21) olive++
          if(pixels[i+3]===0) transparent++
        }
        return {sage,olive,transparent,width:img.naturalWidth}
      },href)
      assert.ok(colors.sage>100,rel+" should feature the sage snake")
      if(rel==="icon"){
        assert.ok(colors.olive>100 && colors.transparent>0,"Rounded S favicon")
      } else {
        assert.equal(colors.width,180)
        assert.equal(colors.transparent,0,"Full-bleed launcher portrait")
      }
    }
    console.log("Updated after stale HTML. Network requests:",requests)
  } finally {
    await browser.close()
    server.close()
  }
}
run().catch(e=>{ console.error(e); process.exitCode=1 })
