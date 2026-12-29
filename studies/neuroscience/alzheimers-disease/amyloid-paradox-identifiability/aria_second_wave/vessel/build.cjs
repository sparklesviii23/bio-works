const fs=require('node:fs');
const path=require('node:path');
const esbuild=require('esbuild');
const threeLicense=fs.readFileSync(path.join(__dirname,'node_modules','three','LICENSE'),'utf8');
fs.writeFileSync(path.join(__dirname,'THREE-LICENSE.txt'),threeLicense);
esbuild.buildSync({
  absWorkingDir:__dirname,entryPoints:['scene.js'],outfile:'vessel.js',
  target:'es2020',format:'iife',bundle:true,minify:true,legalComments:'none',
  banner:{js:'/*! Includes Three.js\n'+threeLicense.trim()+'\n*/'}
});
