// Tidevault. Integer raster primitives shared by the browser and PNG exporter.
let seed=772, rand=n=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296*n)|0
const ink='080919',gold='e6a655',cream='ffefbd',bronze='955036',steel='556180',navy='131831',white='fffbed'
const assets={}
function sprite(name,w=16,h=16){
 const a={w,h,p:Array(w*h).fill(null)}
 if(name)assets[name]=a
 return a
}
function dot(a,x,y,c){if(x>=0&&x<a.w&&y>=0&&y<a.h)a.p[y*a.w+x]=c}
function box(a,x,y,w,h,c){for(let i=0;i<w;i++)for(let j=0;j<h;j++)dot(a,x+i,y+j,c)}
function line(a,x,y,X,Y,c){
 let n=Math.max(Math.abs(x-X),Math.abs(y-Y),1)
 for(let i=0;i<=n;i++)dot(a,Math.round(x+(X-x)*i/n),Math.round(y+(Y-y)*i/n),c)
}
function paste(a,b,x,y){if(typeof b=='string')b=assets[b]
 b.p.forEach((c,i)=>{if(c)dot(a,x+i%b.w,y+Math.floor(i/b.w),c)})}
function rot(b,name){let a=sprite(name,b.h,b.w);b.p.forEach((c,i)=>dot(a,b.h-1-Math.floor(i/b.w),i%b.w,c));return a}
function spin(b,key,names){assets[key+names[0]]=b;for(let s of names.slice(1))b=rot(b,key+s)}
function pattern(name,s,colors){
 let rows=s.trim().split('\n'),a=sprite(name,Math.max(...rows.map(r=>r.length)),rows.length)
 rows.forEach((r,y)=>[...r].forEach((k,x)=>{if(k!='.')dot(a,x,y,colors[+k])}));return a
}
function disc(a,x,y,r,c){for(let j=-Math.ceil(r);j<=r;j++)for(let i=-Math.ceil(r);i<=r;i++)if(i*i+j*j<=r*r)dot(a,x+i,y+j,c)}
function frame(a,x,y,w,h,c=gold,b=navy){
 box(a,x+2,y,w-4,h,c);box(a,x,y+2,w,h-4,c);box(a,x+1,y+1,w-2,h-2,c)
 box(a,x+2,y+1,w-4,h-2,b);box(a,x+1,y+2,w-2,h-4,b)
}
function glow(a,x,y,r,rgb,power=1){
 for(let j=-r;j<=r;j++)for(let i=-r;i<=r;i++){
 let f=1-Math.hypot(i,j)/r;if(f<=0)continue
 let v=parseInt(a.p[(y+j)*a.w+x+i],16)||0
 f=Math.floor(f*f*power*16+((i+j)&1)*.48)/16
 if(f)dot(a,x+i,y+j,rgb.map((k,n)=>Math.min(255,((v>>(16-n*8))&255)+Math.floor(k*f)).toString(16).padStart(2,'0')).join(''))
 }}
const rock=[ink,'11172d','1d2641','2a3956','374b66','51637b','737f8e','9a958e']
for(let t=0;t<12;t++){
 let a=sprite('slab'+t),k=['253550','293a55','23324d','273651'][t%4]
 box(a,0,0,16,16,'141f36');box(a,1,1,15,15,k);box(a,2,1,12,1,'374967');box(a,1,2,1,11,'304360')
 for(let i=0;i<22;i++)box(a,rand(14)+1,rand(14)+1,1+rand(4),1+rand(2),['273853','2b3d58','22314c',k][rand(4)])
 if(t%3==1){let x=rand(7)+3;for(let y=0;y<10;y++){x+=rand(3)-1;dot(a,x,y,'17263e');dot(a,x+1,y,'384965')}}
 if(t>8)for(let i=0;i<37;i++)box(a,rand(9),rand(8),2,1,['213643','3b5b47','61703d','293d41'][rand(4)])
}
pattern('wall',`
0111111111111110
1666666555666661
1555554444455551
1333333333333331
1222111111112221
1442155555412441
1432144444312341
1432133333312341
1432133222312341
1332122222212331
1222111111112221
1555555544455551
1444444444444441
1333333333333331
0111111111111110
0000000000000000`,rock)
const metal=[ink,'391f29','65382c',bronze,'b8733e',gold,cream,white,'394059','252841']
pattern('pillar',`
.00000000000000.
0655555665555550
0588835665388840
0588355335538840
0583543993453840
0535439559345340
0554395665934540
0653956776593560
0553955665593550
0444394554934440
0434439993444340
0493443993443940
0499344334439940
0499934444399930
0433333553333330
.00000000000000.`,metal)
pattern('lamp',`
......0440......
.....046540.....
....04566540....
..045432234540..
.04655555555640.
..033466664330..
...0456776540...
...0456776540...
...0456776540...
...0356776530...
..044566665440..
.04554333345540.
....03566530....
.....045540.....
......0440......
.......00.......`,metal)
pattern('lotus',`
.......6.......
...4..676..4...
.4.65.676.56.4.
.5466567656654.
..55655655655..
...445888544...
.2223456543222.
123332444233321
.1222221122221.
...111...111...`,[ink,'10404a','287368','59a57b','af4873','eb7f95','ffc4bb',white,gold])
pattern('fruit',`
..........00....
.......0036600..
.......036650...
....00.035500...
...043033000....
..04774444220...
.0477644465420..
.0466444444420..
.0444444444320..
.0444344443320..
.0344333433320..
.0233333333220..
..02333233220...
...022202220....
....000.000.....
................`,[ink,'41132f','831333','cc1637','ff3f46','52984b','bad75d',white])
const sun=sprite('sunfruit')
sun.p=assets.fruit.p.map(c=>({'831333':'8f3d1c','cc1637':'de6912','ff3f46':'ffba25','ffce90':'fffada'}[c]||c))
const ivory=[ink,'483644','97796d','c9ad89','e7d1aa','fff1ca',white,'b36121','ffac21','ffdf56']
spin(pattern('',`
................
....000000......
..0045655400....
.023565655440...
023456100005500.
0345560890145500
0784561100555440
0897456565542100
0897456565542100
0784561100555440
0345560890145500
023456100005500.
.023565655440...
..0045655400....
....000000......
................`,ivory),'head-',['E','S','W','N'])
function scales(u,v){let d=Math.abs(u-7.5)+Math.abs(v)
 if(Math.abs(v)>6)return ink
 if(d<=5)return ivory[[6,9,8,7,1][Math.max(0,Math.floor(d)-1)]]
 let r=Math.floor(u+Math.abs(v)%4*.7)%5
 return ivory[Math.max(1,Math.min(6,6-Math.floor(Math.abs(v)*.55)-(r==0?2:0)-(v>3?1:0)))]}
for(let mode of ['body','corner','tail']){
 let a=sprite()
 for(let x=0;x<16;x++)for(let y=0;y<16;y++){
 let u=x,v=y-7.5
 if(mode=='corner'){u=Math.atan2(y+.5,15.5-x)*10;v=Math.hypot(y+.5,15.5-x)-8}
 if(mode=='tail'){v=(y-7.5-2*Math.sin(x*.27))/(.12+.88*x/15)}
 if(Math.abs(v)<=7)dot(a,x,y,scales(u,v))
 }
 spin(a,mode+'-',mode=='body'?['EW','NS']:mode=='corner'?['NE','ES','SW','WN']:['W','N','E','S'])
}
const blue=[30,135,255],orange=[255,103,12]
for(let kind of ['blue','orange'])for(let t=0;t<8;t++){
 let a=sprite(kind+t,32,32),pal=kind=='blue'?['142479','1049d7','0084ff','16ccff','99fcff',white]:['831932','cc3013','ff6500','ffac18','ffec75',white]
 for(let i=0;i<32;i++)for(let j=0;j<32;j++){
 let x=i-15.5,y=j-15.5,r=Math.hypot(x,y),p=Math.atan2(y,x)+r*.32-t*Math.PI/12
 let f=Math.cos(3*p)+.33*Math.cos(6*p+r)
 if(r<4)dot(a,i,j,'04041a')
 else if(r<11.25)dot(a,i,j,pal[Math.max(0,Math.min(5,Math.floor(2+f*2+(r<5?1:0)-(r>9?1:0))))])
 else if(r<15&&Math.sin(p*7+r)>0.88&&rand(3)==1)dot(a,i,j,pal[2+rand(3)])
 }}
for(let state of ['locked','open']){
 let a=sprite(state,48,32)
 for(let x of [0,32]){paste(a,'wall',x,16);paste(a,'pillar',x,3)}
 box(a,16,5,16,27,ink)
 for(let i=0;i<4;i++){
 let c=[bronze,gold,cream,bronze][i]
 for(let x=0;x<48;x++){let d=Math.abs(23.5-x);dot(a,x,Math.floor(Math.min(10,d*.65))+i,c)}
 for(let x of [12+i,32+i])box(a,x,10,1,22,c)
 }
 if(state=='locked'){
 for(let x=17;x<=30;x+=3){box(a,x,6,1,26,bronze);box(a,x,9,1,6,gold)}
 box(a,16,20,16,2,bronze)
 frame(a,20,13,8,9,cream,ink);frame(a,19,18,10,9,ink,gold)
 box(a,21,19,6,1,cream);box(a,23,21,2,4,ink);box(a,22,21,4,2,ink)
 }else for(let i=0;i<4;i++)box(a,16,31-i*2,16,1,['639b98','38626b','28465b','15253d'][i])
 for(let x of [0,32]){box(a,x,16,16,16,null);paste(a,'lamp',x,0)}
 paste(a,'pillar',16,-4)
}
const font='A e911f99 B e99e99e C 7888887 D e99999e E f88e88f F f88e888 G 788b997 H 999f999 I e44444e J 7111196 K 99acaa9 L 888888f M 9ff9999 N 9ddbb99 O 6999996 P e99e888 Q 69999b7 R e99ea99 S 788611e T e444444 U 9999996 V 9999966 W 9999ff9 X 9966699 Y aa44444 Z f11248f 0 6999996 1 4c4444e 2 691248f 3 e11611e 4 99af222 5 f88e11e 6 688e996 7 f112244 8 6996996 9 6997116 : 0040040 / 1122448 - 000f000'.split(' ')
function label(a,x,y,s,c=cream,space=6){
 for(let k of s){if(k!=' '){let g=font[font.indexOf(k)+1]
 for(let j=0;j<7;j++)for(let i=0;i<4;i++)if(parseInt(g[j],16)&(8>>i))dot(a,x+i,y+j,c)}
 x+=space}}
pattern('heart',`
.0000.0000.
04554045540
05444444440
04444444430
.043444430.
..0333330..
...03220...
....020....
.....0.....`,[ink,ink,'941239','ca273e','fe5654','ffce90'])
let portrait=sprite('portrait',32,26)
frame(portrait,0,0,32,26,gold,ink)
for(let i=0;i<10;i++){let y=23-i,x=9+Math.floor((i/5)**2);disc(portrait,x,y,5,ivory[2]);disc(portrait,x,y,4,ivory[4]);disc(portrait,x,y,i%4,ivory[7])}
paste(portrait,'head-E',12,2)
let pause=sprite('pause',18,18);frame(pause,0,0,18,18);for(let x of [5,10])box(pause,x,5,3,8,cream)
let timer=sprite('clock',14,16);disc(timer,7,9,6,gold);disc(timer,7,9,5,ink);box(timer,5,1,5,2,gold);box(timer,7,5,1,5,cream);box(timer,7,9,4,1,cream)
function meter(n){let a=sprite('energy'+n,65,10);frame(a,0,0,65,10,bronze,ink)
 for(let i=0;i<6;i++){box(a,3+i*10,2,9,6,i<n?'1291a8':'28344d');box(a,3+i*10,3,9,2,i<n?'75fff6':steel)}return a}
for(let i=0;i<=6;i++)meter(i)
const W=544,H=320,X=72,Y=72,cell=([x,y])=>[X+x*16,Y+y*16],same=(a,b)=>a[0]==b[0]&&a[1]==b[1]
const blocks=[[7,1],[7,2],[20,2],[17,7],[7,10],[18,10],[2,8]],ports=[[4,4],[20,8]],food=[[1,1],[18,4],[11,10],[3,11],[23,11]]
const start=[[16,4],[15,4],[14,4],[13,4],[13,5],[13,6],[12,6],[11,6],[10,6],[9,6],[9,7],[9,8],[8,8],[7,8],[6,8],[5,8],[4,8]]
let terrain=sprite('',W,H),decor=sprite('',W,H),ground=sprite('',W,H)
box(terrain,0,0,W,H,'05091a')
for(let i=0;i<5300;i++){let x=rand(W),y=rand(H);box(terrain,x,y,rand(12)+1,1,['08142a','0a2034','0e3042','0c243b','08182d'][rand(5)])}
for(let x=0;x<25;x++)for(let y=0;y<13;y++){
 let edge=Math.min(x,y,24-x,12-y)==0
 paste(terrain,'slab'+(edge&&rand(3)?9+rand(3):rand(9)),...cell([x,y]))}
// Worn brass inlay and reflected light on wet slate
for(let x=-46;x<46;x++)for(let y=-46;y<46;y++){
 let r=Math.hypot(x,y),p=Math.atan2(y,x),k=Math.cos(p*8)
 if((Math.abs(r-42)<.7||Math.abs(r-39)<.55||Math.abs(r-30-5*k)<.65||Math.abs(r-16-9*k)<1.3||r<6)&&rand(6))
 dot(terrain,272+x,176+y,rand(3)?'716251':'947a53')}
for(let i=0;i<1700;i++){
 let x=X+rand(400),y=Y+rand(208)
 if(Math.sin((x+y*1.37)/25)+Math.cos(x/34-y/24)>.95)
 box(terrain,x,y,1+rand(5),1,['345572','36617a','427e8c','28506a'][rand(4)])}
for(let i=0;i<700;i++){
 let x=rand(400),y=rand(208),u=x+y*1.32+Math.sin(y/9)*4
 if(Math.sin(u/27)>.54&&Math.cos((x-y)/46)>.15){
 let l=rand(12)+1
 for(let j=0;j<l;j++){let a=x+X-j,b=y+Y+Math.floor(j*.75)
 if(a<X||b>=Y+208)continue
 box(terrain,a,b,rand(3)+1,1,['31516c','355975','386781','478499'][rand(4)])}}}
for(let i=0;i<4;i++)for(let j=0;j<25;j++)if(i<2||j<13){
 let x=i<2?72+j*16:i==2?56:472,y=i<2?i==0?56:280:72+j*16
 paste(decor,'wall',x,y)
 if(j%4==0)paste(decor,'pillar',x,y)}
for(let x of [48,464])for(let y of [48,280]){for(let i=0;i<2;i++)for(let j=0;j<2;j++)paste(decor,'wall',x+16*i,y+16*j);paste(decor,'pillar',x+8,y+8)}
for(let x of [18,525])for(let y of [66,158,250]){
 for(let j=0;j<46;j++){let u=x+rand(26)-13;box(decor,u,y+rand(15),1,rand(30),['165373','358da1','6bbaca','103650'][rand(4)])}
 for(let j=0;j<40;j++)box(decor,x-16+rand(32),y+32+rand(8),rand(7)+1,1,['50aabd','dafafa','105481'][rand(3)])}
for(let x of [20,523])for(let y of [69,161,253]){
 for(let i=-19;i<=19;i++){
 let b=y-Math.round(Math.sqrt(361-i*i))
 for(let j=0;j<8;j++)dot(decor,x+i,b+j,[ink,steel,rock[3],rock[2],rock[4],bronze,gold,ink][j])}
 for(let u of [x-19,x+12]){box(decor,u,y,8,23,rock[2]);box(decor,u+2,y,2,23,rock[4]);box(decor,u,y,8,2,gold)}
 paste(decor,'pillar',x-8,y-22)
}
function frond(n){
 let a=sprite('fern'+n,32,32)
 for(let i=0;i<7;i++){
 let p=i*.48+.12,r=11+rand(6)
 for(let j=0;j<r;j++){
 let x=15+Math.round(Math.cos(p)*j),y=28-Math.round(Math.sin(p)*j*1.49)-Math.floor(j/4),b=Math.round(Math.sin(j/r*Math.PI)*3.3)
 let col=['071928','0d3644','115361','1b706f','338778','66aa88']
 for(let k=-b-1;k<=b+1;k++){
 let u=x+Math.round(Math.sin(p)*k),v=y+Math.round(Math.cos(p)*k)+Math.abs(k>>1)
 dot(a,u,v,col[Math.abs(k)>b?0:k==0?1:k<0?2:3+(i%2)+(j%4==0?1:0)])}
 }}
 return a}
for(let i=0;i<3;i++)frond(i)
for(let i=0;i<68;i++){
 let x=rand(2)?rand(44)-15:484+rand(45),y=rand(300)+20
 if(y%92<24&&x>0&&x<513)continue
 paste(decor,'fern'+rand(3),x,y)}
for(let i=0;i<46;i++){let x=rand(528);if(Math.abs(x-256)>36)paste(decor,'fern'+rand(3),x,rand(2)?18+rand(14):283+rand(17))}
for(let x of [20,506])for(let y of [102,195,270])paste(decor,'lotus',x,y)
paste(ground,terrain,0,0);paste(ground,decor,0,0)
for(let [x,y] of [[4,4],[20,8],[11,1],[6,10],[17,6]]){let [u,v]=cell([x,y]);glow(ground,u,v,64,[2,30,45])}
for(let [x,y] of [...[104,184,344,424].flatMap(x=>[[x,64],[x,288]]),...[64,480].flatMap(x=>[[x,112],[x,240]])]){
 glow(ground,x,y,42,[163,76,14]);paste(ground,'lamp',x-8,y-8);glow(ground,x,y,13,[104,43,0])
 for(let i=0;i<26;i++)box(ground,x+rand(12)-6,y+10+rand(18),1+rand(4),1,['ac6433','e8a047','704339'][rand(3)])}
for(let [x,y] of blocks.map(cell)){box(ground,x-2,y+3,19,16,'121427');paste(ground,'pillar',x,y)}
function portal(a,pos,index,t){
 let [x,y]=cell(pos);x+=8;y+=8
 for(let i=-20;i<20;i++)for(let j=-20;j<20;j++){
 let r=Math.hypot(i+.5,j+.5)
 if(r<20&&r>10){let k=(20-r)**2/260
 dot(a,x+i,y+j,ground.p[(y+j+Math.round((j+i*.5)*k))*W+x+i+Math.round((i-j*.5)*k)])}}
 glow(a,x,y,38,index?orange:blue,1.25);paste(a,(index?'orange':'blue')+t,x-16,y-16)
}
const dirs=[[1,0],[0,1],[-1,0],[0,-1]],dir=(p,q)=>'ESWN'[dirs.findIndex(([x,y])=>p[0]+x==q[0]&&p[1]+y==q[1])]
function draw(state,t=0){
 let {snake,fruits,lives,score,energy,time}=state,a=sprite('',W,H)
 paste(a,ground,0,0);paste(a,fruits.length?'locked':'open',248,56)
 for(let x of [256,288])glow(a,x,64,28,[132,63,8])
 ports.forEach((p,i)=>portal(a,p,i,t))
 for(let [x,y] of fruits.map(cell)){glow(a,x+8,y+8,20,[110,6,10]);box(a,x+3,y+12,10,3,'181126');paste(a,x==X+3*16||x==X+23*16?'sunfruit':'fruit',x,y)}
 snake.forEach(p=>{let [x,y]=cell(p);box(a,x+1,y+4,14,13,'0f1123')})
 snake.forEach((p,i)=>{
 let d=dir(p,snake[i-1]||p),e=dir(p,snake[i+1]||p)
 if(!d&&i>0)d=dir(p,ports.find(q=>dir(p,q))||p)
 if(!e&&i<snake.length-1)e=dir(p,ports.find(q=>dir(p,q))||p)
 let k=i==0&& !dir(p,snake[1])?'head-'+(state.facing||'E'):i==0?'head-'+'WNES'[dirs.findIndex(([x,y])=>p[0]+x==snake[1][0]&&p[1]+y==snake[1][1])]:i==snake.length-1?'tail-'+'WNES'['ESWN'.indexOf(d)]:
 ['EW','NS','NE','ES','SW','WN'].map(s=>(s=='EW'||s=='NS'?'body-':'corner-')+s).find(s=>s.slice(-2).includes(d)&&s.slice(-2).includes(e))
 paste(a,k||'body-EW',...cell(p))})
 frame(a,6,3,532,28,gold,ink);paste(a,portrait,10,4)
 for(let x of [124,219,297,365,447]){box(a,x,10,1,14,bronze);disc(a,x,17,2,gold)}
 for(let i=0;i<5;i++)if(i<lives)paste(a,'heart',51+i*14,13);else frame(a,51+i*14,13,10,8,steel,ink)
 label(a,136,14,'SCORE',gold);label(a,173,14,String(score).padStart(6,'0'))
 paste(a,'fruit',230,9);label(a,251,14,String(12-fruits.length).padStart(2,'0')+'/12')
 label(a,313,14,'LV 04');paste(a,'energy'+energy,374,12);paste(a,'clock',455,9)
 label(a,476,14,String(Math.floor(time/60)).padStart(2,'0')+':'+String(time%60).padStart(2,'0'));paste(a,'pause',514,8)
 return a}
const initial={snake:start,fruits:food,lives:4,score:18740,energy:4,time:156}
const shot=draw(initial)
function advance(s,d){
 const v=dirs[d],next=p=>[p[0]+v[0],p[1]+v[1]]
 let q=next(s.snake[0]),portalIndex=ports.findIndex(p=>same(p,q))
 if(portalIndex>=0)q=next(ports[1-portalIndex])
 let eat=s.fruits.some(p=>same(p,q)),gate=same(q,[12,0])
 if(q[0]<0||q[0]>=25||q[1]<0||q[1]>=13||blocks.some(p=>same(p,q))||s.snake.slice(0,eat?undefined:-1).some(p=>same(p,q))||(gate&&s.fruits.length)){
 s.lives--;return s.lives?'HIT':'LOST'}
 s.snake.unshift(q);s.facing='ESWN'[d]
 if(eat){s.fruits=s.fruits.filter(p=>!same(p,q));s.score+=100;s.energy=Math.min(6,s.energy+1)}
 else s.snake.pop()
 return gate?'WON':'PLAY'
}
const board=sprite('',W,432),sheet=sprite('',W,112),rects={}
box(sheet,0,0,W,112,'0b0e1e');box(sheet,0,0,W,1,gold)
function row(title,x,y,names,pitch,height=16){
 label(sheet,x+2,y,title,gold,5)
 names.forEach((n,i)=>{
 let a=assets[n],u=x+i*pitch+Math.floor((pitch-a.w)/2),v=y+10+Math.floor((height-a.h)/2)
 rects[n]=[u,v,a.w,a.h];paste(sheet,a,u,v)})}
const keys=k=>Object.keys(assets).filter(n=>n.startsWith(k))
row('01  SERPENT',6,6,[...keys('head'),...keys('body'),...keys('corner'),...keys('tail')],19)
row('02  SLATE',283,6,keys('slab'),21)
row('03  MASONRY',6,39,['wall','pillar','lamp','lotus','fruit','sunfruit'],18,19)
row('04  GATE',119,35,['locked','open'],54,32)
row('05  BLUE RIFT',239,35,keys('blue'),37,32)
row('06  FERN',6,75,keys('fern').slice(0,2),34,32)
row('07  HUD',81,75,['portrait'],34,32)
;['heart','clock','pause','energy4'].forEach((n,i)=>row('',[116,134,151,172][i],75,[n],assets[n].w,32))
row('08  EMBER RIFT',239,75,keys('orange'),37,32)
paste(board,shot,0,0);paste(board,sheet,0,H)
if(typeof window=='undefined'){
const fs=require('fs'),z=require('zlib')
function num(i){let b=Buffer.alloc(4);b.writeUInt32BE(i);return b}
function chunk(k,b){let p=Buffer.concat([Buffer.from(k),b]);return Buffer.concat([num(b.length),p,num(z.crc32(p))])}
function png(file,a,s=1){
 const w=a.w*s,h=a.h*s,data=Buffer.alloc((w*4+1)*h)
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
 let c=a.p[Math.floor(y/s)*a.w+Math.floor(x/s)]
 if(c)data.writeUInt32BE(parseInt(c+'ff',16),y*(w*4+1)+1+x*4)}
 fs.writeFileSync(file+'.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([num(w),num(h),Buffer.from([8,6,0,0,0])])),chunk('IDAT',z.deflateSync(data)),chunk('IEND',Buffer.alloc(0))]))}
png('board',board,4);png('native',board);png('gameplay',shot);png('sheet',sheet);
fs.mkdirSync('sprites',{recursive:true})
for(let [n,a] of Object.entries(assets))png('sprites/'+n,a)
let guide=sprite('',W,H);paste(guide,shot,0,0)
for(let i=0;i<26;i++)box(guide,X+16*i,Y,1,208,steel)
for(let i=0;i<14;i++)box(guide,X,Y+16*i,400,1,steel)
for(let [x,y] of [...blocks,...ports,...start,...food,[12,0]].map(cell))disc(guide,x+8,y+8,1,white)
png('grid',guide)
png('terrain',terrain);png('surround',decor)
fs.writeFileSync('layout.json',JSON.stringify({origin:[X,Y],tile:16,columns:25,rows:13,exit:[12,0],blocks,ports,...initial,sheet:rects},null,2))
}
else {
const canvas=document.querySelector('canvas'),ctx=canvas.getContext('2d'),pixels=ctx.createImageData(W,H)
let s,mode,d,queue,last,elapsed,slow,frameNo
function reset(){s=structuredClone(initial);mode='READY';d=0;queue=[];last=elapsed=slow=frameNo=0}
function paint(){
 let a=draw(s,frameNo%8)
 if(['WON','LOST','PAUSE','HIT'].includes(mode)){
 frame(a,187,163,170,25,gold,ink)
 const msg={WON:'ESCAPED   R TO REPLAY',LOST:'GAME OVER   R TO RETRY',PAUSE:'PAUSED   SPACE TO RESUME',HIT:'HIT   TURN TO CONTINUE'}[mode]
 label(a,272-msg.length*3,172,msg)}
 for(let i=0;i<a.p.length;i++){let c=parseInt(a.p[i],16);pixels.data.set([c>>16,c>>8&255,c&255,255],i*4)}
 ctx.putImageData(pixels,0,0)}
function toggle(){if(mode=='PAUSE'||mode=='READY')mode='PLAY';else if(mode=='PLAY')mode='PAUSE';paint()}
onkeydown=e=>{
 let k=e.key.toLowerCase(),n=['arrowright','arrowdown','arrowleft','arrowup'].indexOf(k)
 if(n<0)n=['d','s','a','w'].indexOf(k)
 if(e.repeat)return
 if(k=='r')reset()
 if(k==' ')toggle()
 if(k=='shift'&&s.energy&&mode=='PLAY'&&!slow){slow=10;s.energy--}
 if(n>=0&&!['WON','LOST','PAUSE'].includes(mode)){
 let prev=queue.at(-1)??d
 if((prev+2)%4!=n&&queue.length<2){queue.push(n);mode='PLAY'}}
 paint()}
canvas.onclick=e=>{if(e.offsetX*W/canvas.clientWidth>510&&e.offsetY*H/canvas.clientHeight<32)toggle()}
reset();paint()
setInterval(()=>{
 if(mode!='PLAY')return
 frameNo++;elapsed+=100;last+=100
 if(elapsed>=1000){elapsed=0;if(--s.time<=0)mode='LOST'}
 if(mode=='PLAY'&&last>=(slow?400:200)){
 last=0;let turn=queue.shift()??d;mode=advance(s,turn)
 if(mode=='HIT')queue=[]
 else d=turn
 if(slow)slow--}
 paint()
},100)
}
