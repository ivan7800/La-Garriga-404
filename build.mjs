import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.dirname(fileURLToPath(import.meta.url));
const mods=['core','weather-core','settings-core','render','previews','map-data','city-sim','game'];
const names=Object.fromEntries(mods.map(m=>[m,m.replaceAll('-','_')]));
let js='';
for(const m of mods){
 let src=fs.readFileSync(path.join(root,'src',m+'.mjs'),'utf8'),exports=[];
 src=src.replace(/import\s*\{([^}]+)\}\s*from\s*['"]\.\/([^'"]+)\.mjs['"];?/g,(_,items,name)=>'const {'+items+'}='+names[name]+';');
 src=src.replace(/export\s+(const|function|class)\s+(\w+)/g,(_,type,name)=>(exports.push(name),type+' '+name));
 js+='const '+names[m]+'=(()=>{\n'+src+'\nreturn {'+exports.join(',')+'};\n})();\n';
}
const html=fs.readFileSync(path.join(root,'src/template.html'),'utf8').replace('/*BUNDLE*/',()=>js.replace(/<\/script/gi,'<\\/script'));
fs.writeFileSync(path.join(root,'LA-GARRIGA-VICE-404.html'),html);
