const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const [url,out]=process.argv.slice(2);
(async()=>{
 const browser=await chromium.launch({headless:true,args:['--enable-gpu','--use-gl=angle','--use-angle=metal']});
 try{
  for(const [name,width,height] of [['portrait-fitted',480,800],['landscape',1460,888]]){
   const page=await browser.newPage({viewport:{width,height},deviceScaleFactor:1});
   const errors=[];
   page.on('pageerror',err=>errors.push(String(err)));
   page.on('console',msg=>{if(/ERROR|Parse Error|shader compilation failed/i.test(msg.text())){errors.push(msg.text());if(errors.length<4)console.log(msg.text());}});
   await page.goto(url+'?inspect');await page.waitForFunction(()=>window.proofReady,null,{timeout:65000});
   await page.locator('#status').waitFor({state:'detached'});let id=0;
   async function query(opts={}){
    await page.evaluate(q=>window.query=q,{id:++id,...opts});await page.waitForFunction(n=>window.layout?.id===n,id);
    await page.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))));
    return page.evaluate(()=>window.layout);
   }
   const snap=(label,clip)=>page.screenshot({path:path.join(out,label+'.png'),...(clip?{clip}:{})});
   const data=await query();
   fs.writeFileSync(path.join(out,name+'.json'),JSON.stringify(data));
   await snap(name);
   if(name==='landscape'){
    for(const mode of ['static','ground','lift','wood','specimens']){
      await query({mode});await snap(mode);
    }
    await query({mode:'static',wind:true});await page.waitForTimeout(400);await snap('wind',{x:0,y:100,width:295,height:350});
    await query({mode:'live',wind:false});
    let state=data,empty=false,opened=false;const trace=[];
    for(let j=0;j<160 && state.phase!=='WON';j++){
      state=await query({ticks:12});
      trace.push([state.charlie,state.score,state.phase,state.opening]);
      if(!empty && state.score===1 && state.charlie[0]>=5){await snap('empty-altar',{x:443,y:248,width:195,height:126});empty=true;}
      if(!opened && state.opening===1){await snap('open-gate',{x:350,y:0,width:780,height:205});opened=true;}
      if(state.phase==='LOST')throw Error('Route lost');
    }
    fs.writeFileSync(path.join(out,'route.json'),JSON.stringify(trace));
    if(!empty||!opened||state.phase!=='WON'||state.score!==3)throw Error('Incomplete gameplay proof');
   }
   await page.close();if(errors.length)throw Error(errors[0]);
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
