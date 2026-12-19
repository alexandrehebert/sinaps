const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
(async()=>{
 const [origin,out]=process.argv.slice(2);
 const browser=await chromium.launch({headless:true,args:['--enable-gpu','--use-gl=angle','--use-angle=metal']});
 const errors=[];
 try{
  const page=await browser.newPage({viewport:{width:1460,height:888},deviceScaleFactor:1});
  page.on('console',m=>{if(/ERROR:|SCRIPT ERROR/.test(m.text())){errors.push(m.text());console.error(m.text())}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(origin+'?inspect');await page.waitForFunction(()=>window.mapReady,null,{timeout:65000});
  await page.locator('#status').waitFor({state:'detached'});let id=0;
  async function read(ticks=0){
   await page.evaluate(req=>window.requestMap=req,{id:++id,ticks});
   await page.waitForFunction(q=>window.mapResult?.id===q,id);
   return await page.evaluate(()=>window.mapResult);
  }
  const snap=name=>page.screenshot({path:path.join(out,name+'.png')});
  const initial=await read();await page.waitForTimeout(300);await snap('first-bites');
  await page.setViewportSize({width:480,height:800});await page.waitForTimeout(450);await snap('portrait');
  await page.setViewportSize({width:1460,height:888});await page.waitForTimeout(400);
  let last=initial,scored=false,opened=false;const trace=[];
  for(let i=0;i<160 && last.phase!=='WON';i++){
   last=await read(12);trace.push(last);
   if(!scored && last.score===1 && last.head[0]>=5){await snap('collected');scored=true}
   if(!opened && last.gate===1){await snap('open');opened=true}
   if(last.phase==='LOST')throw Error('Unexpected lost run');
  }
  fs.writeFileSync(path.join(out,'route.json'),JSON.stringify({initial,final:last,opened,scored,trace},null,2));
  if(!opened||!scored||last.phase!=='WON'||last.score!==3)throw Error('Route incomplete');
  if(errors.length)throw Error(errors[0]);
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
