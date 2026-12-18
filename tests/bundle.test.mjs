import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
const root=path.dirname(path.dirname(fileURLToPath(import.meta.url))),html=fs.readFileSync(path.join(root,'LA-GARRIGA-VICE-404.html'),'utf8');
test('standalone bundle smoke in mocked DOM/WebGL (not real browser)',async()=>{
 const nodes=new Map(),events={},winEvents={},storage=new Map();let frame,now=1000,gamepads=[];
 const gl=new Proxy({getShaderParameter:()=>true,getProgramParameter:()=>true,createShader:()=>({}),createProgram:()=>({}),createBuffer:()=>({}),getAttribLocation:()=>1,getUniformLocation:()=>1},{get:(t,k)=>k in t?t[k]:typeof k==='string'&&k.toUpperCase()===k?1:()=>{}});
 const ctx=new Proxy({createLinearGradient:()=>({addColorStop(){}})},{get:(t,k)=>t[k]??(()=>{})});
 class El {
  constructor(tag='div',id=''){this.tagName=tag.toUpperCase();this.id=id;this.children=[];this.dataset={};this.style={};this.hidden=false;this.value='';this.checked=false;this.clientWidth=1000;this.clientHeight=700;this.width=220;this.height=196;this.classList={add(){},remove(){}};this._html='';this._text='';}
  set innerHTML(val){this._html=val;for(const m of val.matchAll(/<([a-z]+)[^>]*\bid="([^"]+)"/g))nodes.set(m[2],new El(m[1],m[2]));}
  get innerHTML(){return this._html;}
  set textContent(v){this._text=String(v);}get textContent(){return this._text;}
  getContext(type){return type==='webgl'?gl:ctx;}
  querySelector(q){return (this._q??=new Map()).get(q)||(()=>{let e=new El(q==='canvas'?'canvas':'span');this._q.set(q,e);return e;})()}
  querySelectorAll(){return [new El('span'),new El('span')];}
  append(...els){this.children.push(...els);}
  addEventListener(k,cb){(this.events??={})[k]=cb;}
  setPointerCapture(){}
  click(){return this.onclick?.({target:this});}
 }
 class Input extends El{}class Select extends El{}
 for(const m of html.matchAll(/<([a-z]+)[^>]*\bid="([^"]+)"/g))nodes.set(m[2],new El(m[1],m[2]));
 const touch=new Map([...html.matchAll(/<button data-key="([^"]+)"/g)].map(m=>{const el=new El('button');el.dataset.key=m[1];return [m[1],el];}));
 const doc={getElementById:id=>nodes.get(id),createElement:tag=>new El(tag),querySelectorAll:q=>q==='[data-key]'?[...touch.values()]:[],addEventListener:(k,cb)=>events[k]=cb};
 const window={addEventListener:(k,cb)=>winEvents[k]=cb,innerWidth:1000,innerHeight:700};const execution={document:doc,window,localStorage:{getItem:k=>storage.get(k)||null,setItem:(k,v)=>storage.set(k,v)},navigator:{getGamepads:()=>gamepads},performance:{now:()=>now},requestAnimationFrame:cb=>{frame=cb;},devicePixelRatio:1,HTMLInputElement:Input,HTMLSelectElement:Select,Image:class {},console};
 storage.set('garriga-vice-rc3',JSON.stringify({credits:9000}));
 vm.createContext(execution);vm.runInContext(html.match(/<script>([\s\S]*)<\/script>/)[1],execution);assert.ok(window.__LG404,'bundle initialization');
 const state=()=>window.__LG404.state(),click=id=>nodes.get(id).click(),key=(code)=>winEvents.keydown({code,target:new El(),repeat:false,preventDefault(){}}),up=code=>winEvents.keyup({code}),tick=(n)=>{for(let i=0;i<n;i++){now+=16;frame(now);}};
 click('start');assert.equal(state().menu,null);tick(1);
 // Exercise actual bundled keyboard/touch listeners and camera-independent sign.
 key('ArrowUp');tick(22);let heading=state().vehicle.heading;
 key('ArrowLeft');tick(3);assert.ok(state().vehicle.heading>heading);up('ArrowLeft');
 for(let i=0;i<3;i++){heading=state().vehicle.heading;key('ArrowRight');tick(3);up('ArrowRight');assert.ok(state().vehicle.heading<heading);click('camera');}
 const left=touch.get('KeyA');assert.ok(left);
 heading=state().vehicle.heading;left.onpointerdown({pointerId:8,preventDefault(){}});tick(3);assert.ok(state().vehicle.heading>heading);
 left.events.pointercancel({pointerId:8});heading=state().vehicle.heading;tick(3);assert.equal(state().vehicle.heading,heading);
 up('ArrowUp');winEvents.blur();click('settings');click('reset');
 // Start opens and closes settings on controller edge; holding must not toggle repeatedly.
 const buttons=Array.from({length:17},()=>({pressed:false,value:0}));gamepads=[{mapping:'standard',axes:[0,0,0,0],buttons}];
 buttons[9]={pressed:true,value:1};tick(2);assert.equal(state().menu,'settings');
 buttons[9]={pressed:false,value:0};tick(1);buttons[9]={pressed:true,value:1};tick(2);assert.equal(state().menu,null);
 gamepads=[];tick(1);
 const before=state().vehicle;key('KeyW');tick(100);up('KeyW');assert.ok(Math.hypot(state().vehicle.x-before.x,state().vehicle.z-before.z)>1);assert.equal(state().map,'osm');assert.ok(state().traffic>5&&state().peds>5);
 click('camera');assert.equal(state().view,1);click('garage');assert.equal(state().menu,'garage');assert.equal(nodes.get('fleet').children.length,6);nodes.get('fleet').children[5].click();assert.equal(state().car,'aureon');assert.equal(state().credits,500);assert.ok(JSON.parse(storage.get('garriga-vice-rc3')).owned.includes('ion'));nodes.get('fleet').children[5].click();assert.equal(state().car,'ion');assert.equal(state().menu,null);
 click('enter');assert.equal(state().mode,'walk');let walking=state().walker.heading;key('ArrowLeft');tick(3);up('ArrowLeft');assert.ok(state().walker.heading>walking);walking=state().walker.heading;key('KeyD');tick(3);up('KeyD');assert.ok(state().walker.heading<walking);click('enter');assert.equal(state().mode,'drive');
 click('route');assert.equal(state().menu,'missions');assert.equal(nodes.get('missionslist').children.length,6);nodes.get('missionslist').children[0].click();assert.ok(state().route.length>0);click('route');click('cancelmission');assert.equal(state().route,null);
 click('garage');click('custom');nodes.get('paint').value='#171b20';nodes.get('trim').value='#ddd2be';nodes.get('rim').value='black';click('apply');assert.equal(state().paint,'#171b20');click('interiors');assert.equal(nodes.get('roomlist').children.length,5);nodes.get('roomlist').children[1].click();assert.equal(state().interior,'lounge');assert.equal(state().mode,'walk');click('enter');assert.equal(state().interior,null);assert.equal(state().map,'osm');click('settings');assert.equal(state().menu,'settings');nodes.get('quality').value='low';nodes.get('quality').onchange({target:nodes.get('quality')});assert.equal(state().quality,'low');
 nodes.get('weatherpick').value='rain';nodes.get('weatherpick').onchange({target:nodes.get('weatherpick')});assert.equal(state().weather,'rain');
 // Ensure bad import reports a failure without replacing current map.
 const input=nodes.get('osm');input.files=[{size:20,text:async()=>'{bad json'}];await input.onchange({target:input});assert.equal(state().map,'osm');assert.ok(nodes.get('importStatus').textContent.includes('No se ha cambiado'));
 click('resume');assert.equal(state().menu,null);tick(3);assert.ok(JSON.parse(storage.get('garriga-vice-rc3')).car==='ion');
});
