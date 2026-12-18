import test from 'node:test';
import assert from 'node:assert/strict';
import {FLEET,stepDrive,stepWalk} from '../src/core.mjs';
import {padFrame,DEFAULTS,InputState,movementKey} from '../src/settings-core.mjs';

// In Renderer.lookAt the screen-right vector is up × camera-back.
// For a heading h and a chase/cockpit camera looking forward, it is (-cos(h), sin(h)).
const right=(h)=>({x:-Math.cos(h),z:Math.sin(h)});
const alongRight=(vector,h)=>vector.x*right(h).x+vector.z*right(h).z;
const nose=h=>({x:Math.sin(h),z:Math.cos(h)});
const delta=(a,b)=>({x:a.x-b.x,z:a.z-b.z});
const flat={bounds:{minX:-1000,maxX:1000,minZ:-1000,maxZ:1000},roads:[{a:{x:0,z:-1000},b:{x:0,z:1000},width:2000}],buildings:[],water:[]};
const initial=(heading,speed=10)=>({x:0,z:0,heading,speed});
const headings=[0,Math.PI/2,Math.PI,-Math.PI/2,0.63];
for(const [key,expected] of [['KeyA',-1],['KeyD',1]]){
 test('forward '+key+' moves the car toward the expected camera side at all headings',()=>{
  for(const heading of headings)for(const car of FLEET){
   const v=initial(heading);
   stepDrive(v,new Set(['KeyW',key]),car,flat,.05);
   assert.ok(expected*alongRight(v,heading)>0,car.id+' '+heading);
   assert.ok(expected*alongRight(delta(nose(v.heading),nose(heading)),heading)>0);
  }
 });
 test('reverse '+key+' rotates the nose oppositely while the rear travels toward the requested side',()=>{
  for(const heading of headings){
   const v=initial(heading,-5);
   stepDrive(v,new Set(['KeyS',key]),FLEET[0],flat,.05);
   assert.ok(expected*alongRight(v,heading)>0);
   assert.ok(expected*alongRight(delta(nose(v.heading),nose(heading)),heading)<0);
  }
 });
}
test('opposing steering inputs cancel and a stationary car does not spin',()=>{
 for(const heading of headings){
  const v=initial(heading);stepDrive(v,new Set(['KeyW','KeyA','KeyD']),FLEET[0],flat,.05);assert.equal(v.heading,heading);
  const stopped=initial(heading,0);stepDrive(stopped,new Set(['KeyD']),FLEET[0],flat,.05);assert.equal(stopped.heading,heading);
 }
});
test('standard gamepad stick left and right feed the same directional controls',()=>{
 const buttons=Array.from({length:17},()=>({pressed:false,value:0}));
 for(const [x,expected] of [[-1,-1],[1,1]]){
  buttons[7]={pressed:true,value:1};
  const frame=padFrame({mapping:'standard',axes:[x,0,0,0],buttons},'drive',DEFAULTS);
  const v=initial(.74);
  stepDrive(v,frame.keys,FLEET[0],flat,.05);
  assert.ok(expected*alongRight(v,.74)>0);
 }
});

test('walking turns visibly left/right and moves correctly in both directions',()=>{
 for(const heading of headings)for(const [key,expected] of [['KeyA',-1],['KeyD',1]]){
  const v=initial(heading,0);
  stepWalk(v,new Set(['KeyW',key]),flat,.05);
  assert.ok(expected*alongRight(v,heading)>0);
  assert.ok(expected*alongRight(delta(nose(v.heading),nose(heading)),heading)>0);
  const backward=initial(heading,0);
  stepWalk(backward,new Set(['KeyS',key]),flat,.05);
  assert.ok(expected*alongRight(delta(nose(backward.heading),nose(heading)),heading)>0);
  assert.ok(expected*alongRight(backward,heading)<0);
 }
});
test('all arrow aliases and both shift keys map consistently',()=>{
 for(const [raw,key] of [['ArrowLeft','KeyA'],['ArrowRight','KeyD'],['ArrowUp','KeyW'],['ArrowDown','KeyS'],['ShiftRight','ShiftLeft'],['ShiftLeft','ShiftLeft'],['Space','Space']])assert.equal(movementKey(raw),key);
 assert.equal(movementKey('KeyG'),null);
});
test('releasing one of two physical keys does not cancel the other',()=>{
 const input=new InputState();input.pressKey('ArrowLeft');input.pressKey('KeyA');input.releaseKey('KeyA');
 assert.deepEqual([...input.keys()],['KeyA']);input.releaseKey('ArrowLeft');assert.equal(input.keys().size,0);
});
test('touch and keyboard remain independent, including multiple touches and clearing',()=>{
 const input=new InputState();input.pressKey('KeyD');input.pressPointer(1,'KeyD');input.pressPointer(2,'KeyW');input.releaseKey('KeyD');
 assert.deepEqual([...input.keys()],['KeyD','KeyW']);input.releasePointer(1);assert.deepEqual([...input.keys()],['KeyW']);
 input.clear();assert.equal(input.keys().size,0);
});
test('horizontal D-pad steers, not weather; deadzone and disabling controller are honored',()=>{
 const buttons=Array.from({length:17},()=>({pressed:false,value:0}));
 for(const [index,key] of [[14,'KeyA'],[15,'KeyD']]){
  buttons[index]={pressed:true,value:1};
  const frame=padFrame({mapping:'standard',axes:[0,0,0,0],buttons},'walk',DEFAULTS);
  assert.ok(frame.keys.has(key));assert.equal(frame.actions.length,0);
  buttons[index]={pressed:false,value:0};
 }
 const controller={mapping:'standard',axes:[.05,0,0,0],buttons};
 assert.equal(padFrame(controller,'walk',DEFAULTS).keys.size,0);
 assert.equal(padFrame({...controller,axes:[1,0,0,0]},'walk',{...DEFAULTS,gamepad:false}).keys.size,0);
});
test('walk shift sprint and release stop, collision protects vehicle and walls',()=>{
 const v=initial(0,0);stepWalk(v,new Set(['KeyW','ShiftLeft']),flat,.05);assert.equal(v.speed,6.3);
 stepWalk(v,new Set(),flat,.05);assert.equal(v.speed,0);
 const v2=initial(0,0);stepWalk(v2,new Set(['KeyW']),flat,.05,{x:0,z:.9});assert.equal(v2.z,0);
 const wall={...flat,buildings:[{x:0,z:1.1,w:3,d:1,h:2}]};
 const v3=initial(0,0);for(let i=0;i<20;i++)stepWalk(v3,new Set(['KeyW']),wall,.05);assert.ok(v3.z<.6);
});
