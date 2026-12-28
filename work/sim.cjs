const pw=require('./package');(async()=>{let b=await pw.chromium.launch({executablePath:require('path').resolve('chrome-headless-shell-win64/chrome-headless-shell.exe'),args:['--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:960,height:540},ignoreHTTPSErrors:true});p.on('pageerror',console.log);try{
await p.goto(require('url').pathToFileURL(require('path').resolve('../outputs/Vesper.html')).href);
console.log(await p.evaluate(()=>{
let results=[]
for(let i of [0,1,2,3]){
select(i%3);reset();keys={};live=playing=true;let deaths=0
for(let j=0;j<18000&&playing;j++){
if(i<3&&!dead){
let b=enemies(P).filter(a=>a.type!=3||!units.some(q=>q.team==-1&&q.type==2&&q.hp)).sort((a,b)=>dist(P,a)-dist(P,b))[0];if(!b)break
yaw=Math.atan2(P.x-b.x,P.z-b.z);pitch=Math.atan2(b.y-P.y,dist(P,b));keys.KeyW=dist(P,b)>12;fire=true
for(let code of ['KeyQ','KeyF','KeyE'])if(code!='KeyE'||P.hp<P.max*.7)onkeydown({code})
}
if(playing)step(1/60);if(dead==4)deaths++
}results.push([playing?units.map(a=>[a.type,a.hp,Math.round(a.z)]):goal.innerText,deaths])
}live=false;return JSON.stringify(results)}))
}finally{await b.close()}})()



