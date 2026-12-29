const fs=require('node:fs');
const path=require('node:path');
const read=name=>fs.readFileSync(path.join(__dirname,name),'utf8');
const parts={
 STYLE:read('lab.css'),THEORY:read('theory.js'),MICRO:read('micro/micro.js'),
 VESSEL:read('vessel/vessel.js'),
 EVIDENCE:read('evidence.json'),APP:read('app.js')
};
const out=read('lab.template.html').replace(/\/\*([A-Z]+)\*\//g,(_,name)=>{
 if(!parts[name])throw Error(name);
 return parts[name].replace(/<\/script/gi,'<\\/script');
});
fs.writeFileSync(path.join(__dirname,'lab.html'),out);
