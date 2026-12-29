// Local smoke and visual regression aids. Every screenshot uses the same scene seed.
const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const executablePath=[
  process.env.CHROME_PATH,
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/chromium','/usr/bin/chromium-browser','/usr/bin/google-chrome',
  process.env.ProgramFiles&&path.join(process.env.ProgramFiles,'Google','Chrome','Application','chrome.exe')
].find(p=>p&&fs.existsSync(p));

async function test(browser,flat){
  const page=await browser.newPage({viewport:{width:800,height:430}});
  const failures=[];
  page.on('console',m=>{if(m.type()==='error')failures.push(m.text())});
  page.on('pageerror',m=>failures.push(String(m)));
  await page.setContent('<style>*{margin:0}#host{width:100vw;height:100vh;background:#091522}</style><div id="host"></div>');
  if(flat)await page.evaluate(()=>{
    let base=HTMLCanvasElement.prototype.getContext;
    HTMLCanvasElement.prototype.getContext=function(k,...a){return k==='webgl2'?null:base.call(this,k,...a)};
  });
  await page.addScriptTag({path:path.join(__dirname,'vessel.js')});
  await page.evaluate(()=>{
    window.demo=window.createVessel(document.getElementById('host'));
    window.demo.update({playing:false});
  });
  assert.equal(await page.locator('canvas').count(),1);
  assert.equal(await page.evaluate(()=>!!document.querySelector('canvas').getContext('2d')),flat);
  const settle=()=>page.evaluate(()=>new Promise(res=>requestAnimationFrame(()=>requestAnimationFrame(()=>res()))));
  const patch=async options=>{
    await page.evaluate(options=>window.demo.update(options),options);
    await settle();
  };
  const capture=async (name)=>{
    const target=name&&process.argv.includes('--save')?
      {path:(flat?'2d-':'')+name+'.preview.png'}:{};
    const bytes=await page.screenshot(target);
    assert.ok(bytes.length>8000,'Unexpectedly blank canvas');
    return bytes;
  };
  await settle();
  const base=await capture('cutaway');
  await page.mouse.move(260,240);await page.mouse.down();
  await page.mouse.move(340,222,{steps:2});await page.mouse.up();
  await page.mouse.wheel(0,-86);await settle();
  assert.ok(!base.equals(await capture()),'Camera did not move');
  await page.evaluate(()=>window.demo.reset());await settle();
  assert.ok(base.equals(await capture()),'Camera reset did not restore original view');
  const keys=['caa','plaque','damage','leak'];
  for(const key of keys){
    await patch({[key]:0});
    assert.ok(!base.equals(await capture()),'No visual response for '+key);
    await patch({[key]:{caa:.6,plaque:.6,damage:.45,leak:.55}[key]});
  }
  for(const view of ['tissue','lumen']){
    await patch({view});
    assert.ok(!base.equals(await capture(view)),'View did not switch');
  }
  await patch({view:'cutaway',playing:true,flow:1.55});
  await page.waitForTimeout(300);
  await patch({playing:false});
  const moved=await capture();
  assert.ok(!base.equals(moved),'No motion');
  await page.waitForTimeout(150);
  assert.ok(moved.equals(await capture()),'Motion continued after pause');
  await page.setViewportSize({width:320,height:340});await settle();
  await capture('small');
  await page.evaluate(()=>window.demo.destroy());
  assert.equal(await page.locator('canvas').count(),0);
  assert.deepEqual(failures,[]);
  await page.close();
  console.log((flat?'2D':'3D')+' render, controls, camera, animation and teardown passed');
}

(async()=>{
  const browser=await chromium.launch({executablePath,headless:true,args:['--enable-unsafe-swiftshader']});
  try{for(const flat of [false,true])await test(browser,flat)}
  finally{await browser.close()}
})().catch(err=>{console.error(err);process.exitCode=1});
