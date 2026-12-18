export const FLEET=[
 {id:'aureon',name:'Aureon V12',kind:'Gran turismo',color:'#9c262c',length:4.85,width:1.98,height:1.28,max:77,acc:8.7,grip:1.16,profile:'gt',power:'630 CV',drive:'RWD'},
 {id:'velar',name:'Velar RS',kind:'Superdeportivo',color:'#e4ae44',length:4.6,width:2.06,height:1.12,max:89,acc:11.2,grip:1.34,profile:'super',power:'820 CV',drive:'AWD'},
 {id:'noctis',name:'Noctis Executive',kind:'Berlina de lujo',color:'#253743',length:5.25,width:1.98,height:1.52,max:65,acc:6.7,grip:1.02,profile:'sedan',power:'510 CV',drive:'AWD'},
 {id:'montara',name:'Montara Sovereign',kind:'SUV premium',color:'#40564c',length:5.05,width:2.12,height:1.88,max:62,acc:6.1,grip:.89,profile:'suv',power:'550 CV',drive:'AWD'},
 {id:'elysian',name:'Elysian Spyder',kind:'Roadster',color:'#305b9c',length:4.38,width:1.88,height:1.13,max:74,acc:9.6,grip:1.27,profile:'roadster',power:'590 CV',drive:'RWD'},
 {id:'ion',name:'ION Phantom',kind:'Hiperdeportivo eléctrico',color:'#c6c8cd',length:4.72,width:2.03,height:1.21,max:94,acc:13.1,grip:1.36,profile:'hyper',power:'1.050 CV',drive:'AWD'}
];
export const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
export const dist=(a,b)=>Math.hypot(a.x-b.x,a.z-b.z);
export function distanceToRoad(x,z,r){
 const dx=r.b.x-r.a.x,dz=r.b.z-r.a.z,t=clamp(((x-r.a.x)*dx+(z-r.a.z)*dz)/(dx*dx+dz*dz||1),0,1);
 return Math.hypot(x-r.a.x-dx*t,z-r.a.z-dz*t);
}
export function demoMap(){
 const roads=[],buildings=[],trees=[],places=[],water=[],rails=[],horizontal=[-220,-108,0,108,220],vertical=[-220,-108,0,108,220];
 const road=(x,z,X,Z,name,width=13)=>roads.push({a:{x,z},b:{x:X,z:Z},name,width});
 for(const [i,x] of vertical.entries())road(x,-290,x,290,['Ronda Oest','Carrer del Bosc','Passeig de les Til·les','Carrer del Balneari','Avinguda de l’Estació'][i],i===2?18:13);
 for(const [i,z] of horizontal.entries())road(-290,z,290,z,['Camí de la Serralada','Carrer Nord','Avinguda Central','Carrer del Mercat','Ronda Sud'][i],i===2?18:13);
 let seed=404;const rand=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
 const palette=['#d9c6a9','#c39273','#dfd8c6','#c7b5a0','#b6c4b8','#ead3b3','#ae9781'];
 for(let ix=0;ix<4;ix++)for(let iz=0;iz<4;iz++){
 const x0=vertical[ix]+13,x1=vertical[ix+1]-13,z0=horizontal[iz]+13,z1=horizontal[iz+1]-13;
 if(ix===1&&iz===1){for(let n=0;n<12;n++)trees.push({x:x0+7+rand()*(x1-x0-14),z:z0+7+rand()*(z1-z0-14),h:5+rand()*3}); continue;}
 for(let u=0;u<3;u++)for(let v=0;v<2;v++){
 const w=(x1-x0)/3-5,d=(z1-z0)/2-8,x=x0+(u+.5)*(x1-x0)/3,z=z0+(v+.5)*(z1-z0)/2;
 if(ix===3&&iz===1&&u===2)continue;
 buildings.push({x,z,w,d,h:5+rand()*9,color:palette[Math.floor(rand()*palette.length)],roof:rand()>.25,style:ix===2&&iz===1?'villa':'urban'});
 }
 }
 for(const x of vertical)for(let z=-275;z<=275;z+=28)if(horizontal.every(a=>Math.abs(a-z)>14))trees.push({x:x+10,z,h:4.5+rand()*3});
 for(let z=-290;z<=290;z+=30){trees.push({x:-257+rand()*7,z,h:5+rand()*4});trees.push({x:260+rand()*7,z,h:5+rand()*4});}
 water.push({x:-281,z:0,w:18,d:615});
 rails.push({a:{x:265,z:-310},b:{x:265,z:310}});
 places.push({name:'Estación · sector demo',x:220,z:0},{name:'Plaza del pueblo · demo',x:0,z:-108},{name:'Paseo modernista · demo',x:0,z:108},{name:'Mirador · demo',x:-108,z:-220},{name:'Ribera del Congost · demo',x:-220,z:108},{name:'Garaje 404',x:0,z:0});
 return {type:'demo',label:'Sector ficticio inspirado en La Garriga',bounds:{minX:-305,maxX:305,minZ:-305,maxZ:305},roads,buildings,trees,places,water,rails,spawn:{x:0,z:12,heading:Math.PI}};
}
const cellSize=48,spatialCache=new WeakMap();
const keyCell=(x,z)=>Math.floor(x/cellSize)+','+Math.floor(z/cellSize);
function insert(grid,o,x0,z0,x1,z1){for(let x=Math.floor(x0/cellSize);x<=Math.floor(x1/cellSize);x++)for(let z=Math.floor(z0/cellSize);z<=Math.floor(z1/cellSize);z++){const k=x+','+z;if(!grid.has(k))grid.set(k,[]);grid.get(k).push(o);}}
function spatial(map){if(spatialCache.has(map))return spatialCache.get(map);const buildings=new Map(),roads=new Map(),water=new Map();for(const b of map.buildings)insert(buildings,b,b.x-b.w/2-4,b.z-b.d/2-4,b.x+b.w/2+4,b.z+b.d/2+4);for(const r of map.roads)insert(roads,r,Math.min(r.a.x,r.b.x)-16,Math.min(r.a.z,r.b.z)-16,Math.max(r.a.x,r.b.x)+16,Math.max(r.a.z,r.b.z)+16);for(const w of map.water)insert(water,w,w.x-w.w/2-4,w.z-w.d/2-4,w.x+w.w/2+4,w.z+w.d/2+4);const out={buildings,roads,water};spatialCache.set(map,out);return out;}
export function nearbyRoads(map,x,z){return spatial(map).roads.get(keyCell(x,z))||[];}
export function insidePolygon(x,z,outline){let inside=false;for(let i=0,j=outline.length-1;i<outline.length;j=i++){const a=outline[i],b=outline[j];if((a.z>z)!==(b.z>z)&&x<(b.x-a.x)*(z-a.z)/(b.z-a.z)+a.x)inside=!inside;}return inside;}
function touches(o,x,z,r){if(Math.abs(x-o.x)>o.w/2+r||Math.abs(z-o.z)>o.d/2+r)return false;if(!o.outline)return true;if(insidePolygon(x,z,o.outline))return true;return o.outline.some((p,i)=>distanceToRoad(x,z,{a:p,b:o.outline[(i+1)%o.outline.length]})<r);}
export function blocked(map,x,z,r=1){
 const b=map.bounds;if(!Number.isFinite(x)||!Number.isFinite(z)||x-r<b.minX||x+r>b.maxX||z-r<b.minZ||z+r>b.maxZ)return true;
 const g=spatial(map),k=keyCell(x,z);
 return (g.buildings.get(k)||[]).some(o=>touches(o,x,z,r))||(g.water.get(k)||[]).some(o=>touches(o,x,z,r)&&!nearbyRoads(map,x,z).some(rd=>distanceToRoad(x,z,rd)<Math.max(.5,rd.width*.5-r)));
}
// Heading increases toward screen-left: forward = (sin(h), cos(h)).
// The camera's right vector is (-cos(h), sin(h)), so A increases heading and D decreases it.
export const steering=(keys)=>Number(keys.has('KeyA'))-Number(keys.has('KeyD'));
export function stepDrive(p,keys,car,map,dt){
 dt=clamp(dt,0,.05);
 const f=Number(keys.has('KeyW'))-Number(keys.has('KeyS')),s=steering(keys);
 if(f) p.speed+=f*car.acc*dt*(f<0&&p.speed>0?2.3:1);
 else p.speed*=Math.exp(-.65*dt);
 if(keys.has('Space'))p.speed*=Math.exp(-6*dt);
 const onRoad=nearbyRoads(map,p.x,p.z).some(r=>distanceToRoad(p.x,p.z,r)<r.width/2);
 p.speed=clamp(p.speed,-10,car.max*(onRoad?1:.33));if(!onRoad)p.speed*=Math.exp(-.6*dt);
 if(Math.abs(p.speed)<.035)p.speed=0;
 p.heading+=s*dt*car.grip*(.55+1.6/(1+Math.abs(p.speed)*.06))*Math.sign(p.speed)*Math.min(1,Math.abs(p.speed)/2.5);
 const nx=p.x+Math.sin(p.heading)*p.speed*dt,nz=p.z+Math.cos(p.heading)*p.speed*dt;
 // conservative circular footprint samples along the longitudinal axis
 const ok=(x,z)=>[-car.length*.29,0,car.length*.29].every(k=>!blocked(map,x+Math.sin(p.heading)*k,z+Math.cos(p.heading)*k,car.width*.54));
 if(ok(nx,nz)){p.x=nx;p.z=nz;}else p.speed*=-.14;
}
export function stepWalk(p,keys,map,dt,vehicle=null){
 dt=clamp(dt,0,.05);
 p.heading+=steering(keys)*dt*2.2;
 const direction=Number(keys.has('KeyW'))-Number(keys.has('KeyS'));
 p.speed=direction*(keys.has('ShiftLeft')?6.3:3.9);
 const x=p.x+Math.sin(p.heading)*p.speed*dt,z=p.z+Math.cos(p.heading)*p.speed*dt;
 if(!blocked(map,x,z,.38)&&(!vehicle||dist({x,z},vehicle)>1.25)){p.x=x;p.z=z;}
}
export function importOSM(raw){
 if(!raw||!Array.isArray(raw.elements)||raw.elements.length>160000)throw Error('JSON Overpass inválido o demasiado grande.');
 const lat0=41.685,lon0=2.2866,project=p=>({x:(p.lon-lon0)*83100,z:-(p.lat-lat0)*111195});
 const roads=[],buildings=[],trees=[],places=[],water=[],rails=[];
 const allowed=p=>Number.isFinite(p.x)&&Number.isFinite(p.z)&&Math.abs(p.x)<1500&&Math.abs(p.z)<1500;
 const nodes=new Map(raw.elements.filter(e=>e.type==='node'&&Number.isFinite(e.lat)&&Number.isFinite(e.lon)).map(e=>[e.id,e]));
 for(const e of raw.elements){
 const t=e.tags||{},rawGeom=e.geometry||e.nodes?.map(id=>nodes.get(id));
 const g=Array.isArray(rawGeom)?rawGeom.filter(p=>p&&Number.isFinite(p.lat)&&Number.isFinite(p.lon)).map(project):[];
 if(e.type==='node'&&Number.isFinite(e.lat)&&Number.isFinite(e.lon)){
 const p=project(e);if(!allowed(p))continue;
 if(t.natural==='tree')trees.push({...p,h:6});
 if(t.name&&typeof t.name==='string')places.push({...p,name:t.name.slice(0,100)});
 }
 if(e.type!=='way'||g.length<2)continue;
 if(t.highway&&!['motorway','proposed','construction','steps','path','footway'].includes(t.highway))for(let i=1;i<g.length;i++){
 if(allowed(g[i-1])&&allowed(g[i])&&dist(g[i-1],g[i])>1)roads.push({a:g[i-1],b:g[i],width:clamp(Number(t.width)||(['primary','secondary','tertiary'].includes(t.highway)?10:7),4,22),name:String(t.name||'Calle').slice(0,100)});
 }
 if(t.railway==='rail')for(let i=1;i<g.length;i++)if(allowed(g[i-1])&&allowed(g[i]))rails.push({a:g[i-1],b:g[i]});
 if(t.building&&g.length>=4&&g.every(allowed)){
 const xs=g.map(p=>p.x),zs=g.map(p=>p.z),w=Math.max(...xs)-Math.min(...xs),d=Math.max(...zs)-Math.min(...zs);
 if(w>2&&d>2&&w<150&&d<150){const x=(Math.min(...xs)+Math.max(...xs))/2,z=(Math.min(...zs)+Math.max(...zs))/2;
 buildings.push({x,z,w,d,h:clamp(parseFloat(t.height)||((Number(t['building:levels'])||2)*3),3,28),color:'#d0bfa5',roof:true,outline:g});
 if(t.name)places.push({x,z,name:String(t.name).slice(0,100)});
 }}
 }
 if(roads.length<5)throw Error('No hay suficientes vías válidas dentro de 1,5 km del centro de La Garriga.');
 if(roads.length>16000||buildings.length>6000)throw Error('El sector es demasiado grande para esta edición.');
 const pts=roads.flatMap(r=>[r.a,r.b]);const bounds={minX:Math.min(...pts.map(p=>p.x))-20,maxX:Math.max(...pts.map(p=>p.x))+20,minZ:Math.min(...pts.map(p=>p.z))-20,maxZ:Math.max(...pts.map(p=>p.z))+20};
 // Use conservative rectangle collision; discard building proxies intersecting road centerlines.
 const filtered=buildings.filter(b=>!roads.some(r=>distanceToRoad(b.x,b.z,r)<Math.hypot(b.w,b.d)*.5+r.width*.5));
 const map={type:'osm',label:'OpenStreetMap · geometría de vías real / edificios aproximados',roads,buildings:filtered,trees,water,rails,places,bounds};
 const sp=roads.slice().sort((a,b)=>Math.hypot(a.a.x,a.a.z)-Math.hypot(b.a.x,b.a.z)).find(r=>dist(r.a,r.b)>8&&!blocked(map,(r.a.x+r.b.x)/2,(r.a.z+r.b.z)/2,3));
 if(!sp)throw Error('No se encontró un punto de aparición seguro.');
 map.spawn={x:(sp.a.x+sp.b.x)/2,z:(sp.a.z+sp.b.z)/2,heading:Math.atan2(sp.b.x-sp.a.x,sp.b.z-sp.a.z)};
 return map;
}
export const CAR_PRICES={aureon:0,velar:4800,noctis:1600,montara:2200,elysian:3200,ion:8500};
export function buyCar(saved,id){const price=CAR_PRICES[id];if(!Object.hasOwn(CAR_PRICES,id)||saved.owned.includes(id)||saved.credits<price)return false;saved.credits-=price;saved.owned.push(id);return true;}
export function cleanCondition(raw){return Object.fromEntries(FLEET.map(c=>[c.id,{fuel:clamp(Number.isFinite(raw?.[c.id]?.fuel)?raw[c.id].fuel:100,0,100),health:clamp(Number.isFinite(raw?.[c.id]?.health)?raw[c.id].health:100,0,100)}]));}
export function serviceCar(saved,id,kind){const v=saved.condition[id];if(!v||!['fuel','health'].includes(kind))return false;const cost=Math.ceil((100-v[kind])*(kind==='fuel'?1.5:4));if(!cost||saved.credits<cost)return false;saved.credits-=cost;v[kind]=100;return true;}
export const PROPERTIES=[{id:'studio',name:'Apartamento 404',price:2400,room:'lounge'},{id:'garage',name:'Garaje privado 404',price:4200,room:'garage'},{id:'villa',name:'Villa modernista 404',price:12500,room:'lounge'}];
export function buyProperty(saved,id){const p=PROPERTIES.find(p=>p.id===id);if(!p||saved.properties.includes(id)||saved.credits<p.price)return false;saved.credits-=p.price;saved.properties.push(id);return true;}
export function cleanGame(o){return {properties:[...new Set(Array.isArray(o?.properties)?o.properties.filter(id=>PROPERTIES.some(p=>p.id===id)):[])],condition:cleanCondition(o?.condition),owned:[...new Set(['aureon',...(Array.isArray(o?.owned)?o.owned.filter(id=>FLEET.some(c=>c.id===id)):FLEET.some(c=>c.id===o?.car)?[o.car]:[])])],car:FLEET.some(c=>c.id===o?.car)?o.car:FLEET[0].id,credits:clamp(Number.isSafeInteger(o?.credits)?o.credits:0,0,999999),completed:clamp(Number.isSafeInteger(o?.completed)?o.completed:0,0,9999),sound:o?.sound!==false,custom:cleanCustom(o?.custom),rank:clamp(Number.isSafeInteger(o?.rank)?o.rank:0,0,9999)};}
export const PAINTS=['#9c262c','#e4ae44','#253743','#40564c','#305b9c','#c6c8cd','#171b20','#f0eadc','#8c423e','#805d9b'];
export const TRIMS=['#c49661','#ddd2be','#342e2c','#524438'];
export function cleanCustom(raw){const out={};for(const c of FLEET){const x=raw?.[c.id];if(x&&typeof x==='object')out[c.id]={paint:PAINTS.includes(x.paint)?x.paint:c.color,trim:TRIMS.includes(x.trim)?x.trim:TRIMS[0],rim:x.rim==='black'?'black':'silver'};}return out;}
export function customCar(car,custom){return {...car,...(custom?.[car.id]||{}),color:custom?.[car.id]?.paint||car.color,trim:custom?.[car.id]?.trim||TRIMS[0],rim:custom?.[car.id]?.rim||'silver'};}
