const vm=require('node:vm'),fs=require('node:fs'),assert=require('node:assert/strict')
let tick,canvas={getContext:()=>({createImageData:()=>({data:new Uint8ClampedArray(544*320*4)}),putImageData:()=>{}})}
let sandbox={window:{},document:{querySelector:()=>canvas},structuredClone,setInterval:fn=>tick=fn,assert,console}
const run=src=>vm.runInNewContext(src,sandbox)
run(fs.readFileSync('tide.js','utf8').replace('reset();paint()', 'reset();paint();window.snapshot=()=>({s,mode})'))
sandbox.onkeydown({key:'ArrowRight'})
for(let i=0;i<4;i++)tick()
run('assert.equal(window.snapshot().s.score,18840)')
sandbox.onkeydown({key:' '})
run("assert.equal(window.snapshot().mode,'PAUSE')")
run(`
for(let i of [0,1]){
 let a=structuredClone(initial),[x,y]=ports[i]
 a.snake=[[x-1,y],[x-2,y],[x-3,y]]
 assert.equal(advance(a,0),'PLAY');assert(same(a.snake[0],[ports[1-i][0]+1,ports[1-i][1]]));draw(a)
}
let trial=structuredClone(initial),steps=0
for(let goal of [food[1],food[4],food[2],food[3],food[0],[12,0]]){
 let todo=[trial],seen=new Set(),result
 while(todo.length){
 let base=todo.shift(),key=base.snake[0].join()
 if(seen.has(key))continue
 seen.add(key)
 if(same(base.snake[0],goal)){trial=base;break}
 for(let n=0;n<4;n++){
 let b=structuredClone(base),r=advance(b,n)
 b.steps=(base.steps||0)+1
 if(r=='PLAY'||r=='WON'){b.result=r;todo.push(b)}
 }}
 assert(same(trial.snake[0],goal))
}
assert.equal(trial.result,'WON');assert.equal(trial.fruits.length,0)
console.log('Win in',trial.steps,'steps. Both portals, pickup and pause passed.')
`)
