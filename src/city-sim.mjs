import {dist,blocked,distanceToRoad,nearbyRoads,clamp,FLEET} from './core.mjs';
const K=p=>Math.round(p.x*4)+','+Math.round(p.z*4);
export function createGraph(map,ped=false){
 let nodes=[],by=new Map(),edges=[];
 function node(p){const k=K(p);if(!by.has(k)){by.set(k,nodes.length);nodes.push({x:p.x,z:p.z,id:nodes.length,edges:[]});}return by.get(k);}
 const add=(a,b,r,oneway)=>{const ia=node(a),ib=node(b),len=dist(a,b);if(ia===ib||len<.5)return;const e={from:ia,to:ib,len,width:r.width,road:r};nodes[ia].edges.push(e);edges.push(e);if(!oneway){const re={...e,from:ib,to:ia};nodes[ib].edges.push(re);edges.push(re);}};
 for(const r of [...map.roads,...(ped?(map.paths||[]):[])]){if(map.type==='demo'){const points=[r.a,r.b];for(const q of map.roads){const x=q.a.x,z=r.a.z;if(r.a.z===r.b.z&&q.a.x===q.b.x&&x>=Math.min(r.a.x,r.b.x)&&x<=Math.max(r.a.x,r.b.x)&&z>=Math.min(q.a.z,q.b.z)&&z<=Math.max(q.a.z,q.b.z))points.push({x,z});const X=r.a.x,Z=q.a.z;if(r.a.x===r.b.x&&q.a.z===q.b.z&&X>=Math.min(q.a.x,q.b.x)&&X<=Math.max(q.a.x,q.b.x)&&Z>=Math.min(r.a.z,r.b.z)&&Z<=Math.max(r.a.z,r.b.z))points.push({x:X,z:Z});}points.sort((a,b)=>dist(r.a,a)-dist(r.a,b));for(let i=1;i<points.length;i++)add(points[i-1],points[i],r,false);}else add(r.a,r.b,r,ped?false:r.oneway);}
 // Weakly connected components; routing itself obeys directed edges.
 const links=nodes.map(()=>[]);for(const e of edges){links[e.from].push(e.to);links[e.to].push(e.from);}
 const groups=[];const visited=new Set();for(const n of nodes){if(visited.has(n.id))continue;const q=[n.id];visited.add(n.id);for(let i=0;i<q.length;i++)for(const j of links[q[i]])if(!visited.has(j)){visited.add(j);q.push(j);}groups.push(q);}
 groups.sort((a,b)=>b.length-a.length);const main=new Set(groups[0]||[]);return {nodes,edges,main};
}
export function nearest(graph,p,main=true){let best=-1,d=Infinity;for(const n of graph.nodes){if(main&&!graph.main.has(n.id))continue;const q=dist(n,p);if(q<d){best=n.id;d=q;}}return best;}
export function shortest(graph,start,end){
 if(start<0||end<0||!graph.nodes[start]||!graph.nodes[end])return null;if(start===end)return [];
 const costs=new Float64Array(graph.nodes.length).fill(Infinity),prev=new Array(graph.nodes.length),heap=[];const push=v=>{heap.push(v);for(let i=heap.length-1;i>0;){const p=(i-1)>>1;if(heap[p][0]<=heap[i][0])break;[heap[p],heap[i]]=[heap[i],heap[p]];i=p;}};const pop=()=>{const v=heap[0],x=heap.pop();if(heap.length){heap[0]=x;for(let i=0;;){let j=i*2+1;if(j>=heap.length)break;if(j+1<heap.length&&heap[j+1][0]<heap[j][0])j++;if(heap[i][0]<=heap[j][0])break;[heap[i],heap[j]]=[heap[j],heap[i]];i=j;}}return v;};
 costs[start]=0;push([0,start]);while(heap.length){const [d,i]=pop();if(d!==costs[i])continue;if(i===end)break;for(const e of graph.nodes[i].edges){const next=d+e.len;if(next<costs[e.to]){costs[e.to]=next;prev[e.to]=e;push([next,e.to]);}}}if(!Number.isFinite(costs[end]))return null;const path=[];for(let i=end;i!==start;){const e=prev[i];if(!e)return null;path.unshift(e);i=e.from;}return path;
}
export function routeTo(graph,start,target,map,mode='drive',radius=105){
 if(start<0)return null;const candidates=graph.nodes.filter(n=>graph.main.has(n.id)&&dist(n,target)<=radius).sort((a,b)=>dist(a,target)-dist(b,target)).slice(0,32);for(const n of candidates){if(blocked(map,n.x,n.z,mode==='walk'?.3:1.25))continue;const path=shortest(graph,start,n.id);if(path)return {node:n,path};}return null;
}
function pose(graph,e,t,offset=0){const a=graph.nodes[e.from],b=graph.nodes[e.to],dx=(b.x-a.x)/e.len,dz=(b.z-a.z)/e.len;return {x:a.x+(b.x-a.x)*t+dz*offset,z:a.z+(b.z-a.z)*t-dx*offset,heading:Math.atan2(dx,dz)};}
function seedRand(seed=404){return ()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296);}
function chooseEdge(graph,e,rand,planned=[]){if(planned.length&&planned[0].from===e.to)return planned.shift();const out=graph.nodes[e.to].edges;if(!out.length)return null;const opts=out.filter(q=>q.to!==e.from&&graph.main.has(q.to));return (opts.length?opts:out)[Math.floor(rand()*(opts.length||out.length))];}
// Deterministic simulated junction signals, not surveyed real signal locations.
export function signalized(graph,edge){const n=graph.nodes[edge.to];return !!n&&new Set(n.edges.map(e=>e.to).concat(edge.from)).size>=3;}
export function junctionGreen(graph,edge,time){
 const n=graph.nodes[edge.to];if(!signalized(graph,edge))return true;
 const a=graph.nodes[edge.from],axis=Math.abs(n.x-a.x)>Math.abs(n.z-a.z)?0:1;
 const phase=((time+n.id%17)%28+28)%28;
 return axis===0?phase<12:phase>=14&&phase<26;
}
export class CitySim{
 constructor(map,{cars=22,peds=32}={}){this.map=map;this.graph=createGraph(map);this.pedGraph=createGraph(map,true);this.rng=seedRand();this.signals=this.graph.edges.filter(e=>e.len>=8&&signalized(this.graph,e)).map(e=>({...pose(this.graph,e,1-2.8/e.len,e.width*.5+.35),edge:e}));this.traffic=[];this.peds=[];this.police=[];this.heat=0;this.quiet=0;this.capture=0;this.event='';this.replan=0;this.interior=false;this.lastCollision=-100;this.time=0;this.limit=50;this.spawn(map.spawn,cars,peds);}
 spawn(player,cars,peds){const fill=(array,g,n,ped)=>{let candidates=g.edges.filter(e=>g.main.has(e.from)&&e.len>4&&dist(g.nodes[e.from],player)<700&&dist(g.nodes[e.from],player)>20);if(!candidates.length)candidates=g.edges.filter(e=>g.main.has(e.from)&&e.len>4);for(let i=0;i<n&&candidates.length;i++){const e=candidates[Math.floor(this.rng()*candidates.length)],t=this.rng(),offset=ped?(e.road.kind==='footway'||e.road.kind==='pedestrian'?0:e.width/2+.8):Math.min(1.7,e.width*.23);const p=pose(g,e,t,offset);if(blocked(this.map,p.x,p.z,ped?.28:1.05))continue;array.push({...p,e,t,speed:ped?1.1+this.rng()*.65:5+this.rng()*6,offset,car:FLEET[i%FLEET.length],variant:i%5,phase:this.rng()*Math.PI*2,planned:[]});}};fill(this.traffic,this.graph,cars,false);fill(this.peds,this.pedGraph,peds,true);}
 level(){return Math.min(5,Math.ceil(this.heat/20));}
 incident(type){if(this.time-this.lastCollision<1.6)return;this.lastCollision=this.time;this.heat=clamp(this.heat+(type==='pedestrian'?18:10),0,100);this.quiet=0;this.event='Incidente de tráfico · búsqueda aumentada';}
 startPursuit(){this.heat=Math.max(this.heat,38);this.quiet=0;this.event='Desafío de persecución iniciado';}
 advance(a,g,dt,p,ped=false,police=false){const prevE=a.e,prevT=a.t,prevPlan=a.planned.slice();const rollback=()=>{a.e=prevE;a.t=prevT;a.planned=prevPlan;};let remaining=a.speed*dt,steps=0;if(!ped&&!police){const stop=Math.max(0,(1-a.t)*a.e.len-2.8);if(!junctionGreen(g,a.e,this.time))remaining=Math.min(remaining,stop);for(const other of this.traffic){if(other===a||other.e.from!==a.e.from||other.e.to!==a.e.to||other.t<=a.t)continue;remaining=Math.min(remaining,Math.max(0,(other.t-a.t)*a.e.len-5.5));}}while(remaining>0&&steps++<12){const avail=(1-a.t)*a.e.len;if(remaining<=avail){a.t+=remaining/a.e.len;remaining=0;}else{remaining-=avail;const next=chooseEdge(g,a.e,this.rng,a.planned);if(!next){a.t=1;break;}a.e=next;a.t=0;}}
 const next=pose(g,a.e,a.t,ped?(a.e.road.kind==='footway'||a.e.road.kind==='pedestrian'||a.e.road.kind==='path'?0:a.e.width/2+.8):Math.min(1.6,a.e.width*.23));
 if(blocked(this.map,next.x,next.z,ped?.24:1.05)){const central=pose(g,a.e,a.t,0);if(!blocked(this.map,central.x,central.z,ped?.24:1.05)){Object.assign(a,central);return;}rollback();return;}
 if(!ped&&!police&&dist(next,p)<5&&dist(next,p)<dist(a,p)){rollback();return;}
 if(ped&&dist(next,p)<2&&dist(next,p)<dist(a,p)){rollback();return;}Object.assign(a,next);a.phase+=dt*8;}
 spawnPolice(p){const options=this.graph.edges.filter(e=>this.graph.main.has(e.from)&&e.len>5&&dist(this.graph.nodes[e.from],p)>55&&dist(this.graph.nodes[e.from],p)<150);const e=options[Math.floor(this.rng()*options.length)];if(!e)return;const pos=pose(this.graph,e,.4,0);if(blocked(this.map,pos.x,pos.z,1.1))return;this.police.push({...pos,e,t:.4,speed:13,offset:0,planned:[],phase:0,car:FLEET[2]});}
 step(dt,p,driving){dt=clamp(dt,0,.05);this.time+=dt;this.event='';let closest=nearbyRoads(this.map,p.x,p.z).slice().sort((a,b)=>distanceToRoad(p.x,p.z,a)-distanceToRoad(p.x,p.z,b))[0];this.limit=closest?.kind==='living_street'?20:closest?.kind==='residential'?30:50;const speed=Math.abs(p.speed||0)*3.6;
 if(driving&&speed>this.limit+24&&closest){this.heat=clamp(this.heat+dt*(speed>100?3:1.2),0,100);this.quiet=0;}else this.quiet+=dt;
 for(const a of this.traffic)this.advance(a,this.graph,dt,p);for(const a of this.peds){if(!a.planned.length&&this.rng()<dt*.025){const nodes=this.pedGraph.nodes;const target=nodes[Math.floor(this.rng()*nodes.length)];if(target&&this.pedGraph.main.has(target.id))a.planned=shortest(this.pedGraph,a.e.to,target.id)||[];}this.advance(a,this.pedGraph,dt,p,true);}
 let wanted=this.level();if(wanted){const count=Math.min(3,Math.ceil(wanted/2));if(this.police.length<count)this.spawnPolice(p);this.replan-=dt;if(this.replan<=0){this.replan=2;const target=nearest(this.graph,p);for(const a of this.police){a.planned=shortest(this.graph,a.e.to,target)||[];}}
 for(const a of this.police){a.speed=11+wanted*1.6;this.advance(a,this.graph,dt,p,false,true);}const close=this.police.some(a=>dist(a,p)<12),seen=this.police.some(a=>dist(a,p)<75);this.capture=close&&speed<10?this.capture+dt:Math.max(0,this.capture-dt*1.4);
 if(this.capture>4.5){this.heat=0;this.capture=0;this.police=[];this.quiet=0;this.event='Intercepción · sanción de 150 CR';return 'caught';}
 if(!seen&&this.quiet>7){this.heat=Math.max(0,this.heat-dt*5.2);}else if(this.quiet>22)this.heat=Math.max(0,this.heat-dt*1.1);
 if(this.heat<=.05){this.heat=0;this.police=[];this.event='Búsqueda finalizada';return 'escaped';}
 }else{this.police=[];this.capture=0;}
 return null;}
}
export const MISSIONS=[
 {id:'courier',title:'Entrega de medianoche',desc:'Recoge un encargo de la agencia y entrégalo en otro punto del pueblo.',mode:'drive',stops:2,reward:380,time:180},
 {id:'chauffeur',title:'Cliente de prestigio',desc:'Recoge a un cliente y llévalo a su destino sin incidentes.',mode:'drive',stops:2,reward:450,time:220,clean:true},
 {id:'heritage',title:'Huellas del modernismo',desc:'Visita a pie tres puntos del patrimonio urbano.',mode:'walk',stops:3,reward:320,time:0},
 {id:'trial',title:'Gran ruta 404',desc:'Completa tres controles antes de que termine el cronómetro.',mode:'drive',stops:3,reward:520,time:130},
 {id:'pursuit',title:'Operación Eclipse',desc:'Desafío ficticio de persecución: pierde el nivel de búsqueda antes de agotar el tiempo.',mode:'drive',stops:0,reward:650,time:155},
 {id:'echo',title:'Ecos del silencio',desc:'Investiga tres señales misteriosas en una ruta nocturna original.',mode:'walk',stops:3,reward:480,time:0}
];
export function missionStops(map,graph,pos,def){
 if(!def.stops)return [];const first=nearest(graph,pos);if(first<0)return null;let current=first,previous=pos,out=[];
 const landmarks=(map.places||[]).filter(p=>p.landmark||map.type==='demo');
 const pool=(landmarks.length?landmarks:map.places||[]).slice(0,160);const preferred={courier:['Ajuntament','Cine Alhambra'],chauffeur:['Gran Hotel Balneari Blancafort','Torre Iris'],heritage:['Torre Iris','Casa Barbey','Església de Sant Esteve'],trial:['la Doma','Ajuntament','Plaça del Silenci'],echo:['Plaça del Silenci','Refugi Antiaeri','la Doma']}[def.id]||[];
 for(let i=0;i<def.stops;i++){let choices=pool.filter(p=>!out.some(q=>q.name===p.name)&&dist(previous,p)>55).sort((a,b)=>{const rank=p=>preferred[i]&&p.name.toLowerCase().includes(preferred[i].toLowerCase())?-10000:0;return rank(a)-rank(b)||dist(previous,a)-dist(previous,b);}).slice(0,25);let found=null;for(const p of choices){const result=routeTo(graph,current,p,map,def.mode,110);if(!result)continue;const {node,path}=result;if(out.some(q=>dist(q,node)<38))continue;if(path.length){found={x:node.x,z:node.z,name:p.name,node:node.id,path:path.map(e=>graph.nodes[e.to])};break;}}
 if(!found)return out.length?out:null;out.push(found);current=found.node;previous=found;}
 return out;
}
export class MissionRun{
 constructor(def,stops){this.def=def;this.stops=stops;this.index=0;this.elapsed=0;this.hold=0;this.state='active';this.reason='';}
 step(dt,pos,mode,cityStatus,heat){if(this.state!=='active')return this.state;this.elapsed+=dt;if(this.def.time&&this.elapsed>this.def.time){this.state='failed';this.reason='Tiempo agotado';return this.state;}
 if(this.def.clean&&heat>20){this.state='failed';this.reason='Incidentes durante el encargo';return this.state;}
 if(cityStatus==='caught'){this.state='failed';this.reason='Intercepción';return this.state;}
 if(this.def.id==='pursuit'){if(cityStatus==='escaped'||heat===0&&this.elapsed>6)this.state='complete';return this.state;}
 const q=this.stops[this.index];if(!q){this.state='failed';this.reason='Sin destino';return this.state;}
 if(mode===this.def.mode&&dist(pos,q)<(mode==='walk'?8:10)&&Math.abs(pos.speed||0)<(mode==='walk'?5:2.5)){this.hold+=dt;if(this.hold>.7){this.hold=0;this.index++;if(this.index>=this.stops.length)this.state='complete';}}else this.hold=0;return this.state;}
}
