const pw=require('./package');(async()=>{let b=await pw.chromium.launch({executablePath:require('path').resolve('chrome-headless-shell-win64/chrome-headless-shell.exe'),args:['--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:960,height:540},ignoreHTTPSErrors:true});p.on('pageerror',console.log);try{
const fs=require('fs'),out='../outputs/VesperGodot/'
await p.goto(require('url').pathToFileURL(require('path').resolve('../outputs/Vesper.html')).href)
let data=await p.evaluate(()=>{
let meshes={},materials={},textures={},models={}
function bake(name,root,skip=[]){
let list=models[name]=[]
root.updateWorldMatrix(true,true)
let inv=root.matrixWorld.clone().invert()
root.traverse(o=>{
if(!o.isMesh||!o.visible||skip.includes(o)||skip.includes(o.parent)||o.material===shade)return
let g=o.geometry,m=o.material,t=m.map
if(!meshes[g.id])meshes[g.id]=[...['position','normal','uv'].map(k=>Array.from(g.attributes[k].array)),Array.from(g.index?.array||Array.from({length:g.attributes.position.count},(_,i)=>i))]
if(t&&!textures[t.source.id])textures[t.source.id]=t.image.toDataURL()
materials[m.id]=[m.color.getHexString(),!!m.isMeshBasicMaterial,t?.source.id??-1,t?.repeat.x??1,t?.repeat.y??1,m.transparent]
list.push([String(g.id),String(m.id),inv.clone().multiply(o.matrixWorld).elements])
})}
bake('street',world)
for(let i=0;i<3;i++){select(i);bake('gun'+i,gun);bake('display'+i,gun,gun.children.filter(q=>q.position.y<-.071))}
for(let s of [-1,1])for(let i=0;i<4;i++){let a=spawn(s,i,0,0);bake('unit'+s+'_'+i,a.p,a.legs);if(!i)bake('leg'+s,a.legs[0])}
return {meshes,materials,models,textures}
})
for(let [n,t] of Object.entries(data.textures))fs.writeFileSync(out+n+'.png',Buffer.from(t.split(',')[1],'base64'))
delete data.textures;fs.writeFileSync(out+'art.json',JSON.stringify(data,(k,v)=>typeof v=='number'?Math.round(v*100000)/100000:v))
}finally{await b.close()}})()

