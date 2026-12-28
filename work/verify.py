from pathlib import Path
p=Path('test.cjs')
s=p.read_text().replace("await snap('next')","""await snap('next')
await p.mouse.up();await p.keyboard.up('w')
await p.keyboard.press('q');await p.keyboard.press('e');await p.keyboard.press('Shift');await p.keyboard.press('Space')
await p.evaluate(()=>document.exitPointerLock());await p.waitForTimeout(1400);console.log(await p.evaluate(()=>[live,time,cd,shield]));await p.click('#go');await p.waitForTimeout(300);console.log(await p.evaluate(()=>[live,time]))
await p.setViewportSize({width:1920,height:1080});await p.waitForTimeout(300);await p.screenshot({path:'zoom.jpg',clip:{x:1080,y:570,width:790,height:490}})
""")
p.write_text(s)
