// Fictional activities using OSM place names and real graph nodes; no fabricated locations.
export const TYPES=Object.freeze({taxi:'Taxi',delivery:'Reparto',heritage:'Ruta patrimonial',drive:'Ruta de conducción',photo:'Álbum fotográfico'});
const dist=(a,b)=>Math.hypot(a.x-b.x,a.z-b.z), valid=p=>p&&Number.isFinite(p.x)&&Number.isFinite(p.z);
const normal=s=>String(s??'').normalize('NFD').replace(/\p{Diacritic}/gu,'').toLowerCase().trim();
const safeInt=n=>Number.isSafeInteger(n)&&n>=0?Math.min(n,1e9):0;
export function cleanSave(raw){
 const s=raw&&raw.version===1?raw:{};
 const keys=a=>Array.isArray(a)?[...new Set(a.filter(k=>typeof k==='string'&&k.length<=180))].slice(0,4000):[];
 return {version:1,credits:safeInt(s.credits),completed:Object.fromEntries(Object.keys(TYPES).map(k=>[k,safeInt(s.completed?.[k])])),visited:keys(s.visited),photos:keys(s.photos)};
}
export function readProgress(storage){try{return {progress:cleanSave(JSON.parse(storage.getItem('la-garriga-404.progress.v1'))),ok:true};}catch{return {progress:cleanSave(null),ok:false};}}
export function writeProgress(storage,p){try{storage.setItem('la-garriga-404.progress.v1',JSON.stringify(cleanSave(p)));return true;}catch{return false;}}
export function closestNode(nodes,p,max=Infinity){if(!valid(p))return null;let best=null,d=max;for(const n of nodes||[]){if(!valid(n))continue;const v=dist(n,p);if(v<=d){d=v;best=n;}}return best;}
export function reachable(start,driving){const seen=new Set();if(!start)return seen;const pending=[start];seen.add(start);for(let i=0;i<pending.length;i++){const n=pending[i];for(const edge of (driving?n.out:n.adj)||[]){const next=edge.to;if(next&&!seen.has(next)){seen.add(next);pending.push(next);}}}return seen;}
export function compileStops(city,graph){
 const nodes=(graph?.nodes||[]).filter(valid), bounds=city?.meta?.bounds, out=[],seen=new Set();
 for(const p of city?.places||[]){if(!valid(p)||typeof p.n!=='string'||!p.n.trim()||p.n.length>140)continue;
  if(bounds&&(p.x<bounds.x0||p.x>bounds.x1||p.z<bounds.z0||p.z>bounds.z1))continue;
  const n=closestNode(nodes,p,90);if(!n)continue;
  const key=normal(p.heritage||p.n);if(seen.has(key))continue;seen.add(key);
  out.push({key,name:p.heritage||p.n,heritage:!!p.heritage,x:n.x,z:n.z,poiX:p.x,poiZ:p.z,node:n});
 }
 return out;
}
export function planActivity(type,stops,graph,from,progress){
 if(!Object.hasOwn(TYPES,type)||!valid(from))return null;
 const driving=['taxi','delivery','drive'].includes(type), origin=closestNode(graph?.nodes,from,180);
 if(!origin)return null;
 let current=origin, location=from;const chosen=[];
 const count=type==='drive'||type==='heritage'?3:type==='photo'?1:2;
 const visited=new Set(progress?.visited||[]), photos=new Set(progress?.photos||[]);
 for(let i=0;i<count;i++){
  const allowed=reachable(current,driving);
  const candidates=stops.filter(s=>allowed.has(s.node)&&!chosen.some(c=>c.key===s.key||dist(c,s)<90)&&dist(s,location)>=(i?160:65)&&(!['heritage','photo'].includes(type)||s.heritage));
  candidates.sort((a,b)=>{
   const known=type==='heritage'?visited:type==='photo'?photos:null;
   return (known?(Number(known.has(a.key))-Number(known.has(b.key)))*1e6:0)+dist(a,location)-dist(b,location)||a.key.localeCompare(b.key);
  });
  const next=candidates[0];if(!next)break;chosen.push(next);current=next.node;location=next;
 }
 if(chosen.length<(type==='heritage'?1:count))return null;
 const waypoints=chosen.map(({node,...s})=>s);
 return {type,waypoints,index:0,hold:0,elapsed:0,limit:type==='drive'?Math.max(90,Math.ceil(waypoints.reduce((sum,p,i)=>sum+dist(p,i?waypoints[i-1]:from),0)/3)+60):null};
}
export function targetOf(a){return a?.waypoints?.[a.index]??null;}
export function qualifies(a,pose){const t=targetOf(a);if(!t||!valid(pose)||!Number.isFinite(pose.height)||!Number.isFinite(pose.speed)||!pose.active)return false;
 if(a.type==='photo')return dist(t,pose)<=65&&pose.height<=120&&pose.height>=0&&Math.abs(pose.speed)<=4;
 if(a.type==='heritage')return pose.mode==='walk'&&pose.onGround&&dist(t,pose)<=22&&Math.abs(pose.speed)<=2.5;
 return pose.mode==='drive'&&pose.height<=3&&dist(t,pose)<=18&&Math.abs(pose.speed)<=2.5;
}
export function advanceActivity(a,pose,dt,{photo=false}={}){
 if(!targetOf(a)||!pose?.active||!Number.isFinite(dt)||dt<0)return 'idle';
 a.elapsed+=Math.min(dt,.25);if(a.limit!==null&&a.elapsed>=a.limit)return 'expired';
 if(a.type==='photo'&&!photo)return 'idle';
 if(!qualifies(a,pose)){a.hold=0;return 'idle';}
 a.hold+=Math.min(dt,.25);
 if(a.type!=='photo'&&a.hold<1)return 'idle';
 a.index++;a.hold=0;return targetOf(a)?'checkpoint':'complete';
}
export function awardProgress(p,a){const clean=cleanSave(p);if(!a||!Object.hasOwn(TYPES,a.type)||a.index!==a.waypoints.length||a.rewarded)return clean;
 a.rewarded=true;
 const set=new Set(clean.visited), pics=new Set(clean.photos);let fresh=0;
 if(a.type==='heritage')for(const s of a.waypoints){if(!set.has(s.key)){fresh++;set.add(s.key);}}
 if(a.type==='photo')for(const s of a.waypoints){if(!pics.has(s.key)){fresh++;pics.add(s.key);}}
 const reward={taxi:120,delivery:90,drive:150,heritage:fresh*40,photo:fresh*50}[a.type];
 clean.credits=safeInt(clean.credits+reward);clean.completed[a.type]=safeInt(clean.completed[a.type]+1);clean.visited=[...set];clean.photos=[...pics];return cleanSave(clean);
}
