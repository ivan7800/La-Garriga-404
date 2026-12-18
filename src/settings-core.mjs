export const PRESETS=Object.freeze({low:{scale:.65,samples:2,population:.55,rain:.45},balanced:{scale:.85,samples:2,population:.8,rain:.75},high:{scale:1,samples:4,population:1,rain:1}});
export const DEFAULTS=Object.freeze({version:1,quality:'balanced',volume:.8,sensitivity:1,deadzone:.18,invertY:false,gamepad:true,rainEffects:true,help:true});
const KEY='la-garriga-settings-v1';
const bounded=(v,lo,hi,fallback)=>typeof v==='number'&&Number.isFinite(v)?Math.min(hi,Math.max(lo,v)):fallback;
export function cleanSettings(s){if(!s||s.version!==1)return {...DEFAULTS};const b=k=>typeof s[k]==='boolean'?s[k]:DEFAULTS[k];return {version:1,quality:Object.hasOwn(PRESETS,s.quality)?s.quality:DEFAULTS.quality,volume:bounded(s.volume,0,1,DEFAULTS.volume),sensitivity:bounded(s.sensitivity,.3,2.5,1),deadzone:bounded(s.deadzone,.08,.4,.18),invertY:b('invertY'),gamepad:b('gamepad'),rainEffects:b('rainEffects'),help:b('help')};}
export function readSettings(storage){try{const raw=storage.getItem(KEY);return {settings:cleanSettings(raw?JSON.parse(raw):null),ok:true};}catch{return {settings:{...DEFAULTS},ok:false};}}
export function writeSettings(storage,s){try{storage.setItem(KEY,JSON.stringify(cleanSettings(s)));return true;}catch{return false;}}
export function stick(x,y,d=.18){x=bounded(x,-1,1,0);y=bounded(y,-1,1,0);d=bounded(d,.08,.4,.18);const r=Math.hypot(x,y);if(r<=d)return [0,0];const f=(Math.min(1,r)-d)/(1-d)/r;return [x*f,y*f];}
const down=(p,i)=>!!(p?.buttons?.[i]?.pressed||Number(p?.buttons?.[i]?.value)>.35);
export function padFrame(p,mode,settings=DEFAULTS){const keys=new Set(),actions=[];if(!p||p.mapping!=='standard'||!settings.gamepad)return {keys,actions,look:[0,0]};const [x,y]=stick(p.axes?.[0],p.axes?.[1],settings.deadzone),[rx,ry]=stick(p.axes?.[2],p.axes?.[3],settings.deadzone);const put=(cond,k)=>{if(cond)keys.add(k);};put(x<-.22||down(p,14),'KeyA');put(x>.22||down(p,15),'KeyD');if(mode==='drive'){put(down(p,7)||y<-.25,'KeyW');put(down(p,6)||y>.25,'KeyS');put(down(p,0),'Space');}else{put(y<-.22,'KeyW');put(y>.22,'KeyS');put(down(p,0),'Space');put(mode==='fly'&&down(p,1),'KeyQ');}put(down(p,4),'ShiftLeft');for(const [i,k] of [[2,'KeyE'],[3,'KeyV'],[5,'KeyC'],[8,'KeyJ'],[9,'Escape'],[12,'KeyF'],[13,'KeyL']])if(down(p,i))actions.push(k);return {keys,actions,look:[rx,ry]};}
export function newActions(current,previous){return current.filter(x=>!previous.includes(x));}

// Keep physical sources independent: releasing an arrow must not release A/D
// if that key (or a touch pointer) is still held.
const aliases=Object.freeze({ArrowUp:'KeyW',ArrowDown:'KeyS',ArrowLeft:'KeyA',ArrowRight:'KeyD',ShiftRight:'ShiftLeft'});
export const movementKey=code=>['KeyW','KeyS','KeyA','KeyD','Space','ShiftLeft'].includes(aliases[code]||code)?aliases[code]||code:null;
export class InputState{
 constructor(){this.keyboard=new Map();this.pointers=new Map();}
 pressKey(code){const key=movementKey(code);if(key)this.keyboard.set(code,key);return key;}
 releaseKey(code){this.keyboard.delete(code);}
 pressPointer(id,code){const key=movementKey(code);if(key)this.pointers.set(id,key);return key;}
 releasePointer(id){this.pointers.delete(id);}
 clear(){this.keyboard.clear();this.pointers.clear();}
 keys(){return new Set([...this.keyboard.values(),...this.pointers.values()]);}
}
