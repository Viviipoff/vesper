const pw=require('./package');(async()=>{let b=await pw.chromium.launch({executablePath:require('path').resolve('chrome-headless-shell-win64/chrome-headless-shell.exe'),args:['--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:960,height:540},ignoreHTTPSErrors:true});p.on('pageerror',console.log);try{
await p.goto(require('url').pathToFileURL(require('path').resolve('../outputs/Vesper.html')).href);let snap=async n=>p.screenshot({path:n+'.jpg',quality:92});await snap('menu');await p.click('#go');await p.waitForTimeout(500);await snap('play');console.log(await p.evaluate(()=>[live,time,R.info.render]));await p.mouse.down();await p.keyboard.down('w');await p.waitForTimeout(1500);await snap('fight');await snap('next')
await p.mouse.up();await p.keyboard.up('w')
await p.keyboard.press('q');await p.keyboard.press('e');await p.keyboard.press('Shift');await p.keyboard.press('Space')
await p.evaluate(()=>document.exitPointerLock());await p.waitForTimeout(1400);console.log(await p.evaluate(()=>[live,time,cd,shield]));await p.click('#go');await p.waitForTimeout(300);console.log(await p.evaluate(()=>[live,time]))
await p.setViewportSize({width:1920,height:1080});await p.waitForTimeout(300);await p.screenshot({path:'zoom.jpg',clip:{x:1080,y:570,width:790,height:490}})

}finally{await b.close()}})()

