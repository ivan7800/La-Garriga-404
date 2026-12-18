const radians=Math.PI/180;
const palette={asphalt:'#343c41',sidewalk:'#c4b8a2',line:'#e4d6b3'};
function rgb(h){if(Array.isArray(h))return h;const n=parseInt(h.slice(1),16);return [(n>>16&255)/255,(n>>8&255)/255,(n&255)/255];}
const sub=(a,b)=>a.map((v,i)=>v-b[i]);const dot=(a,b)=>a.reduce((s,v,i)=>s+v*b[i],0);
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const norm=a=>{let l=Math.hypot(...a)||1;return a.map(v=>v/l)};
const scale=(a,s)=>a.map(v=>v*s);
export class Mesh{
 constructor(){this.v=[];}
 tri(a,b,c,col,em=0){const n=norm(cross(sub(b,a),sub(c,a))),k=rgb(col);for(const p of [a,b,c])this.v.push(...p,...n,...k,em);}
 quad(a,b,c,d,col,em=0){this.tri(a,b,c,col,em);this.tri(a,c,d,col,em);}
 box(x,y,z,w,h,d,col,em=0){const a=x-w/2,b=x+w/2,c=z-d/2,e=z+d/2,t=y+h;const A=[a,y,c],B=[b,y,c],C=[b,y,e],D=[a,y,e],E=[a,t,c],F=[b,t,c],G=[b,t,e],H=[a,t,e];this.quad(A,D,C,B,col,em);this.quad(E,F,G,H,col,em);this.quad(B,C,G,F,col,em);this.quad(D,A,E,H,col,em);this.quad(A,B,F,E,col,em);this.quad(C,D,H,G,col,em);}
 slab(a,b,width,y,col){const dx=b.x-a.x,dz=b.z-a.z,l=Math.hypot(dx,dz)||1,ox=dz/l*width/2,oz=-dx/l*width/2;this.quad([a.x-ox,y,a.z-oz],[a.x+ox,y,a.z+oz],[b.x+ox,y,b.z+oz],[b.x-ox,y,b.z-oz],col);}
 cyl(x,y,z,r,h,col,segments=12){for(let i=0;i<segments;i++){let a=i*2*Math.PI/segments,b=(i+1)*2*Math.PI/segments;let p=[x+r*Math.cos(a),y,z+r*Math.sin(a)],q=[x+r*Math.cos(b),y,z+r*Math.sin(b)],P=[p[0],y+h,p[2]],Q=[q[0],y+h,q[2]];this.quad(p,q,Q,P,col);this.tri([x,y+h,z],P,Q,col);}}
 cone(x,y,z,r,h,col,seg=9){for(let i=0;i<seg;i++){let a=i*2*Math.PI/seg,b=(i+1)*2*Math.PI/seg;this.tri([x+r*Math.cos(a),y,z+r*Math.sin(a)],[x+r*Math.cos(b),y,z+r*Math.sin(b)],[x,y+h,z],col);}}
 ball(x,y,z,rx,ry,rz,col,u=10,v=6){for(let i=0;i<u;i++)for(let j=0;j<v;j++){const point=(i,j)=>{let a=i*2*Math.PI/u,b=-Math.PI/2+j*Math.PI/v;return [x+rx*Math.cos(b)*Math.cos(a),y+ry*Math.sin(b),z+rz*Math.cos(b)*Math.sin(a)]};this.quad(point(i,j),point(i+1,j),point(i+1,j+1),point(i,j+1),col);}}
}
const signedArea=p=>p.reduce((sum,a,i)=>{const b=p[(i+1)%p.length];return sum+a.x*b.z-b.x*a.z;},0)/2;
function insideTri(p,a,b,c){const f=(p,q,r)=>(q.x-p.x)*(r.z-p.z)-(q.z-p.z)*(r.x-p.x);const x=f(a,b,p),y=f(b,c,p),z=f(c,a,p);return (x>=-.00001&&y>=-.00001&&z>=-.00001)||(x<=.00001&&y<=.00001&&z<=.00001);}
export function triangulate(outline){let p=outline.filter((a,i)=>!i||Math.hypot(a.x-outline[i-1].x,a.z-outline[i-1].z)>.025);if(p.length>2&&Math.hypot(p[0].x-p.at(-1).x,p[0].z-p.at(-1).z)<.025)p=p.slice(0,-1);if(p.length<3)return [];if(signedArea(p)<0)p=p.slice().reverse();let ids=p.map((_,i)=>i),out=[],guard=0;while(ids.length>3&&guard++<p.length*p.length){let found=false;for(let i=0;i<ids.length;i++){const a=p[ids[(i+ids.length-1)%ids.length]],b=p[ids[i]],c=p[ids[(i+1)%ids.length]];if((b.x-a.x)*(c.z-b.z)-(b.z-a.z)*(c.x-b.x)<=.00001)continue;if(ids.some(k=>p[k]!==a&&p[k]!==b&&p[k]!==c&&insideTri(p[k],a,b,c)))continue;out.push([a,b,c]);ids.splice(i,1);found=true;break;}if(!found)break;}if(ids.length===3)out.push(ids.map(i=>p[i]));return out;}
function flatPolygon(m,p,y,col,em=0){for(const tr of triangulate(p))m.tri(...tr.map(a=>[a.x,y,a.z]),col,em);}
function faceRect(m,a,b,u0,u1,y0,y1,offset,col,em=0){const dx=b.x-a.x,dz=b.z-a.z,len=Math.hypot(dx,dz)||1,ox=dz/len*offset,oz=-dx/len*offset;const p=(u,y)=>[a.x+dx*u+ox,y,a.z+dz*u+oz];m.quad(p(u0,y0),p(u1,y0),p(u1,y1),p(u0,y1),col,em);}
function footprintBuilding(m,b,detail=true){
 let p=b.outline.slice();if(signedArea(p)<0)p.reverse();const {x,z,h}=b,col=b.style==='church'?'#baa88b':b.color,land=!!b.landmark;let roof=b.roof?'#9c644a':'#777b72';
 for(let i=0;i<p.length;i++){const a=p[i],q=p[(i+1)%p.length],L=Math.hypot(a.x-q.x,a.z-q.z);if(L<.1)continue;faceRect(m,a,q,0,1,0,h,0,col);faceRect(m,a,q,0,1,h-.20,h+.06,.07,'#e1cbb0');
  if(detail&&L>2.8){const rows=Math.min(5,Math.max(1,Math.floor(h/3))),cols=Math.min(7,Math.max(1,Math.floor(L/3.2)));for(let f=0;f<rows;f++){const y=1.05+f*2.85;if(y+1.35>h-.20)continue;for(let j=0;j<cols;j++){const mid=(j+.5)/cols,half=Math.min(.18,0.64/L),win=land||((j+f+i)%5===0)?'#9da49a':'#344c51';faceRect(m,a,q,mid-half*1.25,mid+half*1.25,y-.10,y+1.36,.06,'#dcd0b8');faceRect(m,a,q,mid-half,mid+half,y,y+1.24,.095,win,((j+f+i)%5===0?.12:0));faceRect(m,a,q,mid-.04/L,mid+.04/L,y,y+1.24,.105,'#b1b5b1');faceRect(m,a,q,mid-half,mid+half,y+.60,y+.66,.108,'#b1b5b1');if(f>0&&land)faceRect(m,a,q,mid-half*1.35,mid+half*1.35,y-.18,y+.21,.16,'#3e4a46');}}}
  if(detail&&L>3){const mid=.50,w=Math.min(.18,.70/L);faceRect(m,a,q,mid-w,mid+w,.01,2.1,.07,'#5c4d42');faceRect(m,a,q,mid-w*.8,mid+w*.8,.02,1.93,.11,'#3b3e3a');}
 }
 // RC4.1: Mediterranean facade courses, shutters and balcony railings.
 if(detail)for(let i=0;i<p.length;i++){
  const a=p[i],q=p[(i+1)%p.length],L=Math.hypot(a.x-q.x,a.z-q.z);
  if(L<3)continue;
  faceRect(m,a,q,0,1,.04,.48,.045,'#a99d89');
  const rows=Math.min(5,Math.max(1,Math.floor(h/3))),cols=Math.min(7,Math.max(1,Math.floor(L/3.2)));
  for(let f=0;f<rows;f++){
   const y=1.05+f*2.85;if(y+1.35>h-.20)continue;
   if(f>0)faceRect(m,a,q,0,1,y-.48,y-.39,.055,'#c7b49b');
   for(let j=0;j<cols;j++){
    const mid=(j+.5)/cols,half=Math.min(.18,.64/L),sw=Math.min(.27/L,half*.45);
    if((land||f===0)&&(j+i)%3!==0)for(const side of [-1,1]){
     const u=mid+side*(half+sw*.65);
     faceRect(m,a,q,u-sw*.5,u+sw*.5,y,y+1.24,.12,'#52695b');
     for(let k=1;k<5;k++)faceRect(m,a,q,u-sw*.5,u+sw*.5,y+k*.23,y+k*.23+.025,.13,'#819080');
    }
    if(f>0&&land){
     faceRect(m,a,q,mid-half*1.35,mid+half*1.35,y-.18,y-.10,.22,'#d0b99b');
     for(let k=0;k<5;k++){const u=mid-half*1.2+k*half*.6;faceRect(m,a,q,u-.025/L,u+.025/L,y-.10,y+.52,.23,'#394743');}
     faceRect(m,a,q,mid-half*1.35,mid+half*1.35,y+.48,y+.53,.23,'#394743');
    }
   }
  }
 }
 flatPolygon(m,p,h+.02,roof);
 if(b.roof&&p.length<=10&&b.w>4&&b.d>4){let convex=true;for(let i=0;i<p.length;i++){const a=p[i],q=p[(i+1)%p.length],r=p[(i+2)%p.length];if((q.x-a.x)*(r.z-q.z)-(q.z-a.z)*(r.x-q.x)<-.01)convex=false;}if(convex){const cx=p.reduce((a,q)=>a+q.x,0)/p.length,cz=p.reduce((a,q)=>a+q.z,0)/p.length,top=h+Math.min(2.4,Math.min(b.w,b.d)*.19);for(let i=0;i<p.length;i++){let a=p[i],q=p[(i+1)%p.length],a2=[cx+(a.x-cx)*.37,top,cz+(a.z-cz)*.37],q2=[cx+(q.x-cx)*.37,top,cz+(q.z-cz)*.37];m.quad([a.x,h+.05,a.z],[q.x,h+.05,q.z],q2,a2,i%2?'#a56b51':'#945b43');m.tri(a2,q2,[cx,top,cz],'#9c624a');}}}
 if(b.style==='villa'){const r=Math.min(2.0,b.w*.18,b.d*.18);m.cyl(x+b.w*.23,h,z-b.d*.20,r,2.9,'#d6b082',10);m.cone(x+b.w*.23,h+2.9,z-b.d*.20,r*1.18,2.7,'#a85e42',10);}
 if(b.style==='church'){const q=Math.min(2.6,b.w*.23,b.d*.23),tx=x-b.w*.15,tz=z-b.d*.10;m.box(tx,h,tz,q*2,8,q*2,'#b7a487');m.box(tx,h+8,tz,q*2.2,.35,q*2.2,'#c7b698');for(let i of [-1,1]){m.box(tx+i*q*.6,h+5,tz+q+.03,.55,2,.07,'#283132');m.box(tx+i*q*.6,h+5,tz-q-.03,.55,2,.07,'#283132');}m.cone(tx,h+8.35,tz,q*1.4,2.1,'#806d55',4);}
 if(b.style==='townhall'){m.box(x,h,z,Math.min(3,b.w*.24),1.2,Math.min(3,b.d*.24),'#e1cbb0');m.cyl(x,h+1.2,z,.06,2.8,'#565e5b',8);}
 if(b.style==='hotel'||b.style==='cinema')m.box(x,h+.05,z,Math.min(5,b.w*.3),.25,Math.min(3,b.d*.2),'#c4a26d',.25);
}
function building(m,b,detail=true){
 if(b.outline?.length>=3)return footprintBuilding(m,b,detail);
 const {x,z,w,d,h}=b;m.box(x,0,z,w,h,d,b.color);m.box(x,h-.16,z,w+.32,.22,d+.32,'#d7c6a9');
 if(b.roof){const x0=x-w/2,x1=x+w/2,z0=z-d/2,z1=z+d/2,r=Math.min(2.7,w*.16),y=h+.06;
 m.quad([x0,y,z0],[x+r*.15,y+r,z0],[x+r*.15,y+r,z1],[x0,y,z1],'#9c5e46');m.quad([x+r*.15,y+r,z0],[x1,y,z0],[x1,y,z1],[x+r*.15,y+r,z1],'#ae6c50');m.tri([x0,y,z0],[x1,y,z0],[x+r*.15,y+r,z0],b.color);m.tri([x0,y,z1],[x1,y,z1],[x+r*.15,y+r,z1],b.color);}
 if(!detail)return;
 const levels=Math.max(1,Math.floor(h/3)),win='#465c60',trim='#e7d6b7';
 for(let f=0;f<levels;f++){const y=1.05+f*3;if(y+1.25>h-.25)continue;
 for(let j=1;j<=Math.min(11,Math.floor(w/3));j++){let wx=x-w/2+j*w/(Math.min(11,Math.floor(w/3))+1);for(let sg of [-1,1]){m.box(wx,y,z+sg*(d/2+.03),1.25,1.58,.12,trim);m.box(wx,y+.14,z+sg*(d/2+.13),.92,1.25,.1,win);m.box(wx,y+.75,z+sg*(d/2+.19),.92,.055,.04,'#b3b0a1');m.box(wx,y-.12,z+sg*(d/2+.22),1.53,.1,.42,'#e1cbb0');}}
 for(let j=1;j<=Math.min(10,Math.floor(d/3));j++){let wz=z-d/2+j*d/(Math.min(10,Math.floor(d/3))+1);for(let sg of [-1,1]){m.box(x+sg*(w/2+.03),y,wz,.12,1.55,1.25,trim);m.box(x+sg*(w/2+.13),y+.14,wz,.1,1.24,.92,win);}}
 }
 m.box(x,.02,z+d/2+.1,1.65,2.4,.15,'#654d3c');m.box(x,.03,z+d/2+.21,1.38,2.22,.1,'#354346');
 if(b.style==='villa'){for(let sg of [-1,1]){m.box(x+sg*(w/2-.45),.02,z+d/2+.22,.45,h-.1,.45,'#ad7962');m.box(x+sg*(w/2-.45),h,z+d/2+.22,.8,.55,.8,'#aa6549');}m.box(x,h-.8,z+d/2+.13,w,.18,.3,'#93765c');}
}
export function makeWorld(map){
 const m=new Mesh(),b=map.bounds,cx=(b.minX+b.maxX)/2,cz=(b.minZ+b.maxZ)/2;
 if(!map.chunk)m.box(cx,-.26,cz,b.maxX-b.minX+170,.26,b.maxZ-b.minZ+170,'#8e9b72');
 for(const a of map.areas||[]){const c=['forest','wood','scrub'].includes(a.kind)?'#6a805e':['farmland','orchard','vineyard'].includes(a.kind)?'#a49c70':'#8ca66f';flatPolygon(m,a.outline,.011,c);}
 for(const a of map.water){if(a.outline)flatPolygon(m,a.outline,.025,'#537f86',-.2);else m.box(a.x,-.14,a.z,a.w,.19,a.d,'#537f86');}
 if(map.type==='osm')for(const bd of map.buildings){if(!bd.outline)continue;const dx=Math.min(8,bd.h*.58),dz=Math.min(6,bd.h*.39);for(let i=0;i<bd.outline.length;i++){const a=bd.outline[i],b=bd.outline[(i+1)%bd.outline.length];m.quad([a.x,.016,a.z],[b.x,.016,b.z],[b.x+dx,.016,b.z+dz],[a.x+dx,.016,a.z+dz],'#65775d');}}
 for(const r of map.paths||[])m.slab(r.a,r.b,r.width,.032,'#bcb39e');for(const r of map.roads){m.slab(r.a,r.b,r.width+(r.width>=5?2.8:1.0),.037,palette.sidewalk);m.slab(r.a,r.b,r.width,.058,palette.asphalt);}
 if(map.type==='demo')for(const r of map.roads){const L=Math.hypot(r.b.x-r.a.x,r.b.z-r.a.z),dx=(r.b.x-r.a.x)/L,dz=(r.b.z-r.a.z)/L;for(const side of [-1,1])for(let k=12;k<L-10;k+=10){const x=r.a.x+dx*k+dz*side*(r.width/2-.48),z=r.a.z+dz*k-dx*side*(r.width/2-.48);if(map.roads.some(o=>o!==r&&Math.min(Math.abs(o.a.x-o.b.x),Math.abs(o.a.z-o.b.z))<1&&((Math.abs(dx)<.1&&Math.abs(z-o.a.z)<12)||(Math.abs(dz)<.1&&Math.abs(x-o.a.x)<12))))continue;m.slab({x,z},{x:x+dx*8,z:z+dz*8},.10,.071,'#92948b');}}
 for(const r of map.roads){const l=Math.hypot(r.b.x-r.a.x,r.b.z-r.a.z),dx=(r.b.x-r.a.x)/l,dz=(r.b.z-r.a.z)/l;if(l<8||map.type==='osm'&&r.width<7.4)continue;for(let k=5;k<l-4;k+=12){const x=r.a.x+dx*k,z=r.a.z+dz*k;if(map.roads.some(o=>o!==r&&Math.hypot((o.b.x-o.a.x),(o.b.z-o.a.z))>0&&Math.abs((o.b.x-o.a.x)*dz-(o.b.z-o.a.z)*dx)>1&&Math.min(Math.hypot(x-o.a.x,z-o.a.z),Math.hypot(x-o.b.x,z-o.b.z))<9))continue;m.slab({x,z},{x:x+dx*4,z:z+dz*4},.15,.071,palette.line);}
 }
 if(map.type==='demo'){
  // Individual urban plots, curbs and landscaped courtyards.
  const g=[-220,-108,0,108,220];
  for(let ix=0;ix<4;ix++)for(let iz=0;iz<4;iz++){
   const x=(g[ix]+g[ix+1])/2,z=(g[iz]+g[iz+1])/2,w=g[ix+1]-g[ix]-21,d=g[iz+1]-g[iz]-21;
   m.box(x,.005,z,w,.055,d,ix===1&&iz===1?'#91a06c':'#a7a48a');
   if(ix===1&&iz===1){m.box(x,.065,z,6,.03,d,'#d7c7a6');m.box(x,.065,z,w,.03,6,'#d7c7a6');m.cyl(x,.10,z,5.8,.26,'#d4c3a1',20);m.cyl(x,.36,z,4.7,.07,'#52888a',24);m.cyl(x,.38,z,.6,.77,'#d8c6a2',10);m.cyl(x,1.15,z,1.05,.13,'#c7bfac',16);
   for(const s of [-1,1])for(const q of [-1,1]){m.box(x+s*15,.10,z+q*19,8,.50,1.6,'#576d45');m.box(x+s*8,.08,z+q*14,2.4,.43,.65,'#987450');m.box(x+s*8,.48,z+q*14+.32,2.4,.42,.09,'#82664b');}}
  }
 }
 for(const bd of map.buildings)building(m,bd,map.type==='demo'||map.buildings.length<1000);
 for(const t of map.trees.slice(0,900)){for(let i=0;i<16;i++){const a=i*Math.PI/8,b=(i+1)*Math.PI/8;m.tri([t.x+1,.019,t.z+.7],[t.x+1+Math.cos(a)*t.h*.35,.019,t.z+.7+Math.sin(a)*t.h*.30],[t.x+1+Math.cos(b)*t.h*.35,.019,t.z+.7+Math.sin(b)*t.h*.30],'#687c5c');}m.cyl(t.x,0,t.z,.22,t.h*.52,'#685341',7);m.ball(t.x,t.h*.68,t.z,t.h*.34,t.h*.45,t.h*.34,'#496749');m.ball(t.x+.8,t.h*.8,t.z-.3,t.h*.26,t.h*.32,t.h*.26,'#678356');m.ball(t.x-.65,t.h*.76,t.z+.45,t.h*.22,t.h*.25,t.h*.22,'#59764b',9,5);}
 for(const r of map.rails){m.slab(r.a,r.b,3.8,.07,'#756b62');const l=Math.hypot(r.b.x-r.a.x,r.b.z-r.a.z),dx=(r.b.x-r.a.x)/l,dz=(r.b.z-r.a.z)/l;for(const side of [-.75,.75])m.slab({x:r.a.x+dz*side,z:r.a.z-dx*side},{x:r.b.x+dz*side,z:r.b.z-dx*side},.12,.12,'#384248');for(let k=0;k<l;k+=1.4)m.slab({x:r.a.x+dx*k+dz*1.35,z:r.a.z+dz*k-dx*1.35},{x:r.a.x+dx*k-dz*1.35,z:r.a.z+dz*k+dx*1.35},.18,.1,'#56473e');}
 if(map.type==='demo'){
  for(let x=-220;x<=220;x+=110)for(let z=-268;z<=268;z+=38){if(Math.abs(z%108)<14)continue;m.cyl(x+9.4,.06,z,.09,4.6,'#354740',7);m.box(x+8.9,4.52,z,1.05,.14,.36,'#3b4a44');m.box(x+8.9,4.48,z,.7,.07,.29,'#ffe0a0',.7);}
  // Green hills and a stylised mountain skyline beyond the drivable boundary.
  for(let i=0;i<18;i++){let a=i*Math.PI/9,r=490+35*Math.sin(i*4.2);m.ball(Math.cos(a)*r,-15,Math.sin(a)*r,135+36*Math.sin(i),65+55*(.5+.5*Math.sin(i*2.7)),110,i%2?'#78896e':'#647b68');}
  m.box(246,.03,0,9,.42,55,'#c7bca9');m.box(246,.45,-12,7,3.8,20,'#bda88f');m.box(246,4.25,-12,8.5,.4,21,'#704f42');
  // Crossings and a central courtyard.
  for(const z of [-108,0,108])for(let i=-3;i<=3;i++)m.box(i*1.5,.075,z+10,1.0,.008,3.5,'#e3dbbf');
 }
 if(map.type==='osm')for(const r of map.roads){const L=Math.hypot(r.b.x-r.a.x,r.b.z-r.a.z);if(L<26||r.width<5)continue;const dx=(r.b.x-r.a.x)/L,dz=(r.b.z-r.a.z)/L;for(let j=14;j<L-8;j+=34){const ox=dz*(r.width*.5+.52),oz=-dx*(r.width*.5+.52),x=r.a.x+dx*j+ox,z=r.a.z+dz*j+oz;m.cyl(x,.04,z,.075,4.35,'#46534d',7);m.box(x,4.29,z,.58,.13,.36,'#37464a');m.box(x,4.25,z,.39,.07,.29,'#ffe4a9',.85);}}
 if(map.type==='osm')for(const r of map.roads){if(r.name!=='El Passeig')continue;const L=Math.hypot(r.b.x-r.a.x,r.b.z-r.a.z);if(L<7)continue;const dx=(r.b.x-r.a.x)/L,dz=(r.b.z-r.a.z)/L;for(let j=7;j<L-3;j+=13)for(let side of [-1,1]){const x=r.a.x+dx*j+side*dz*(r.width*.5+1.6),z=r.a.z+dz*j-side*dx*(r.width*.5+1.6);if(map.buildings.some(b=>Math.abs(x-b.x)<b.w/2+.5&&Math.abs(z-b.z)<b.d/2+.5))continue;m.cyl(x,.04,z,.2,3.8,'#68594b',8);m.ball(x,4.4,z,2.4,2.3,2.4,'#567b50',12,7);m.ball(x+.8,5.1,z-.5,1.8,1.8,1.8,'#6c8c58',12,6);}}
 // RC4.1: street furniture on the Passeig, kept outside the carriageway.
 if(map.type==='osm')for(const r of map.roads){
  if(r.name!=='El Passeig')continue;
  const L=Math.hypot(r.b.x-r.a.x,r.b.z-r.a.z);if(L<22)continue;
  const dx=(r.b.x-r.a.x)/L,dz=(r.b.z-r.a.z)/L;
  for(let k=11;k<L-8;k+=32){
   const x=r.a.x+dx*k+dz*(r.width*.5+1.05),z=r.a.z+dz*k-dx*(r.width*.5+1.05);
   if(map.buildings.some(b=>Math.abs(x-b.x)<b.w/2+1&&Math.abs(z-b.z)<b.d/2+1))continue;
   m.cyl(x,.04,z,.23,.72,'#49564e',10);m.cyl(x,.76,z,.26,.055,'#303c36',10);
   m.box(x+dx*1.1,.04,z+dz*1.1,.20,.75,.20,'#56635b');
  }
 }
 return m;
}
export function makeWorldChunks(map,size=180){
 if(map.type!=='osm')return [{x:map.spawn.x,z:map.spawn.z,always:true,mesh:makeWorld(map)}];
 const b=map.bounds,g=new Mesh();for(let x=b.minX-350;x<b.maxX+350;x+=100)for(let z=b.minZ-350;z<b.maxZ+350;z+=100)g.box(x+50,-.26,z+50,100,.26,100,'#899873');
 for(let i=0;i<16;i++){const a=i*Math.PI/8,x=(b.minX+b.maxX)/2+Math.cos(a)*1500,z=(b.minZ+b.maxZ)/2+Math.sin(a)*1500;g.ball(x,-30,z,500,130+40*Math.sin(i),430,i%2?'#7b907b':'#6d8470',12,6);}
 const groups=new Map();const get=(x,z)=>{const ix=Math.floor(x/size),iz=Math.floor(z/size),k=ix+','+iz;if(!groups.has(k))groups.set(k,{x:(ix+.5)*size,z:(iz+.5)*size,data:{...map,chunk:true,roads:[],paths:[],water:[],areas:[],buildings:[],trees:[],rails:[]}});return groups.get(k).data;};
 for(const k of ['roads','paths','rails'])for(const r of map[k]||[])get((r.a.x+r.b.x)/2,(r.a.z+r.b.z)/2)[k].push(r);
 for(const k of ['water','areas','buildings','trees'])for(const v of map[k]||[])get(v.x,v.z)[k].push(v);
 return [{always:true,x:0,z:0,mesh:g},...Array.from(groups.values(),g=>({x:g.x,z:g.z,mesh:makeWorld(g.data)}))];
}
function wheel(m,x,y,z,r,w,rim='silver'){
 const n=32;
 for(let i=0;i<n;i++){let a=i*2*Math.PI/n,b=(i+1)*2*Math.PI/n;const p=[x-w/2,y+r*Math.cos(a),z+r*Math.sin(a)],q=[x-w/2,y+r*Math.cos(b),z+r*Math.sin(b)],P=[x+w/2,p[1],p[2]],Q=[x+w/2,q[1],q[2]];m.quad(p,q,Q,P,'#191c20');for(const off of [-w/2-.004,w/2+.004]){const k=.68,pa=[x+off,y+r*k*Math.cos(a),z+r*k*Math.sin(a)],pb=[x+off,y+r*k*Math.cos(b),z+r*k*Math.sin(b)];m.tri([x+off,y,z],pa,pb,i%3===0?(rim==='black'?'#3c454a':'#b9c3c6'):'#273137');}}
}
export function makeCar(c){
 const m=new Mesh(),l=c.length,w=c.width,h=c.height,suv=c.profile==='suv',sedan=c.profile==='sedan',open=c.profile==='roadster',gt=c.profile==='gt',r=suv?.43:.34,base=suv?.34:.24,shoulder=suv?.98:sedan?.83:.68;
 // Soft stylised contact shadow and side skirts.
 for(let i=0;i<32;i++){const a=i*Math.PI/16,b=(i+1)*Math.PI/16;m.tri([0,.007,0],[w*.67*Math.cos(a),.007,l*.54*Math.sin(a)],[w*.67*Math.cos(b),.007,l*.54*Math.sin(b)],'#2e3434');}
 // Body shell shaped with longitudinal cross sections.
 const rings=[[-.50,.78,base+.12,shoulder-.20],[-.47,.90,base+.04,shoulder-.13],[-.43,.97,base,shoulder-.05],[-.24,1,base,shoulder],[.16,1,base,shoulder],[.39,.94,base,shoulder-.10],[.47,.86,base+.06,shoulder-.16],[.50,.78,base+.09,shoulder-.23]].map(([z,k,y,t])=>({z:z*l,pts:[[-w*k/2,y],[-w*k/2,t-.11],[-w*k*.41,t],[w*k*.41,t],[w*k/2,t-.11],[w*k/2,y]]}));
 for(let i=1;i<rings.length;i++)for(let j=0;j<6;j++){const p=rings[i-1],q=rings[i],k=(j+1)%6;const P=(r,j)=>[...r.pts[j],r.z];m.quad(P(p,j),P(q,j),P(q,k),P(p,k),j===5?'#202629':c.color,j===5?0:-.75);}
 for(const g of [rings[0],rings.at(-1)])for(let j=1;j<5;j++)m.tri([...g.pts[0],g.z],[...g.pts[j],g.z],[...g.pts[j+1],g.z],c.color,-.75);
 // Cabin greenhouse, front is +Z. Individual proportions, glass & roof.
 let rear=sedan?-.26:suv?-.39:gt?-.32:-.24,front=sedan?.21:suv?.32:.16,roofRear=suv?-.34:sedan?-.15:-.14,roofFront=suv?.20:sedan?.08:.01;
 const lo=shoulder-.025,top=h,botW=w*.38,topW=w*(suv?.37:.32),r0=rear*l,f0=front*l,r1=roofRear*l,f1=roofFront*l;
 const A=[-botW,lo,r0],B=[botW,lo,r0],C=[botW,lo,f0],D=[-botW,lo,f0],E=[-topW,top,r1],F=[topW,top,r1],G=[topW,top,f1],H=[-topW,top,f1];
 if(!open){m.quad(A,B,F,E,'#324653');m.quad(D,H,G,C,'#3d515c');m.quad(A,E,H,D,'#283941');m.quad(B,C,G,F,'#30434f');
 for(const sx of [-1,1]){const zw=sedan?-.095:suv?-.075:-.07;const xp=sx*(topW+.02);m.quad([sx*(botW+.015),lo,l*(zw-.025)],[sx*(botW+.015),lo,l*(zw+.025)],[xp,top,l*(zw+.025)],[xp,top,l*(zw-.025)],'#243137');}
 m.quad(E,F,G,H,c.profile==='hyper'?'#272f36':c.color,-.5);if(c.profile==='hyper'||c.profile==='super'||c.profile==='sedan'){m.quad([-topW*.83,top+.011,r1+(f1-r1)*.14],[topW*.83,top+.011,r1+(f1-r1)*.14],[topW*.83,top+.011,f1-(f1-r1)*.12],[-topW*.83,top+.011,f1-(f1-r1)*.12],'#253b45',-.9);}for(let sg of [-1,1]){m.box(sg*(botW+.015),lo,-.04, .045,.055,l*.42,'#aab0ad');}}
 else {m.quad(D,H,G,C,'#52717b');m.box(0,lo+.01,-.17*l,w*.61,.12,l*.24,'#1f272c');for(let s of [-1,1])m.box(s*w*.17,lo+.07,-.12*l,.47,.29,.45,'#9b795a');}
 for(let sx of [-1,1])for(let z of [-l*.30,l*.30])wheel(m,sx*(w/2-.11),r,z,r,suv?.30:.26,c.rim);
 // lamps, grille, wheel trim, diffuser, mirrors & brightwork
 for(let sx of [-1,1]){m.box(sx*w*.32,shoulder-.23,l*.50-.009,w*(c.profile==='super'?.17:.22),c.profile==='suv'?.12:.067,.045,'#f1f0cc',1);
 // LED daytime running strips and air intakes.
 m.box(sx*w*.30,shoulder-.30,l*.50-.003,w*.20,.025,.052,'#cedfe2',.95);
 if(c.profile==='super'||c.profile==='hyper'||gt)m.box(sx*w*.30,base+.075,l*.50+.012,w*.26,.12,.038,'#192329');
 if(suv||sedan)m.box(sx*w*.32,base+.09,l*.50+.009,w*.20,.09,.04,'#27353b');m.box(sx*w*.30,shoulder-.17,-l*.50+.01,w*.29,.095,.045,'#f21530',.85);m.box(sx*w*.46,lo+.08,l*.10,.29,.095,.29,c.color);m.box(sx*w*.49,lo+.08,l*.10+.14,.22,.07,.018,'#65767e');m.box(sx*w*.50,shoulder-.045,-.06*l,.018,.045,.23,'#b9bfc4');}
 const grilleW=w*(suv?.56:sedan?.58:gt?.45:.31),grilleH=suv?.32:sedan?.24:gt?.18:.12;
 m.box(0,base+.055,l*.5+.022,grilleW,grilleH,.045,'#172227');
 if(suv||sedan||gt){for(let j=0;j<7;j++)m.box(-grilleW*.43+j*grilleW*.143,base+.065,l*.5+.049,.024,grilleH-.025,.022,'#88959b');m.box(0,base+.045,l*.5+.045,grilleW+.06,.025,.026,'#a4aaa9');}m.box(0,base+.01,-l*.5-.004,w*.65,.14,.035,'#263039');m.box(0,base+.17,-l*.50-.02,.35,.13,.025,'#e6e2d0');m.box(0,base-.035,l*.48,w*.91,.06,.22,'#171c20');
 if(c.profile==='super'||c.profile==='hyper'){m.box(0,shoulder+.15,-l*.4,w*.78,.055,.24,'#222b31');for(const s of [-1,1])m.box(s*w*.24,shoulder-.04,-l*.4,.055,.18,.06,'#222930');}
 // RC4.1: model-specific premium trim, brake vents and rear exhausts.
 for(const s of [-1,1]){
  m.box(s*w*.49,base+.04,0,.045,.055,l*.53,'#242b30',-.25);
  m.box(s*w*.48,shoulder-.19,-l*.12,.028,.025,l*.19,'#9ba6ab',-.45);
  if(c.profile!=='hyper'){m.box(s*w*.31,base+.04,-l*.50-.035,.19,.085,.075,'#9da6aa',-.6);m.box(s*w*.31,base+.055,-l*.50-.079,.13,.048,.012,'#171c20');}
  for(let j=0;j<4;j++)m.box(s*w*.30,base+.12+j*.027,l*.50+.036,w*.13,.012,.014,'#47545b');
 }
 m.box(0,shoulder-.32,l*.50+.036,.31,.095,.025,'#d7d9d4');
 return m;
}
function torusZ(m,x,y,z,R,r,col){const P=(a,b)=>[x+(R+r*Math.cos(b))*Math.cos(a),y+(R+r*Math.cos(b))*Math.sin(a),z+r*Math.sin(b)];for(let i=0;i<36;i++)for(let j=0;j<8;j++){const a=i*Math.PI/18,b=(i+1)*Math.PI/18,c=j*Math.PI/4,d=(j+1)*Math.PI/4;m.quad(P(a,c),P(b,c),P(b,d),P(a,d),col,-.3);}}
export function makeCockpit(c){
 const m=new Mesh(),w=c.width,h=c.height,l=c.length,suv=c.profile==='suv',dash=h*.61,seat=h*.29,z=.60,trim=c.trim||'#c49661';
 m.box(0,.1,-.3,w*.83,.13,l*.54,'#262b2c');m.box(0,dash-.16,z,w*.85,.17,.48,'#292d31',-.1);m.box(0,dash-.02,z+.09,w*.84,.055,.33,trim,-.25);m.box(0,dash-.08,z+.26,w*.90,.09,.43,'#20272b');
 // Long bonnet and door leather; unobstructed view through open windshield frame.
 m.box(0,dash-.18,l*.37,w*.82,.12,l*.24,c.color,-.8);
 for(const side of [-1,1]){m.box(side*w*.43,.24,0,.115,dash-.18,l*.38,trim);m.box(side*w*.43,dash-.05,0,.13,.12,l*.38,'#262a2d');m.box(side*w*.40,seat,-.58,.51,.18,.55,trim);m.box(side*w*.24,seat+.1,-.89,.52,.56,.14,trim);m.box(side*w*.43,dash+.03,.2,.17,.045,.30,'#bdc1bb',-.4);}
 // Digital instruments and centre console.
 m.box(w*.22,dash+.03,z-.13,w*.35,.19,.09,'#171e24');m.box(w*.22,dash+.065,z-.185,w*.31,.11,.015,'#274852',.65);
 for(let i=0;i<11;i++)m.box(w*.12+i*.038,dash+.082,z-.2,.018,.036,.009,i<8?'#d7e8d4':'#e0a461',.95);
 m.box(-.16,dash-.18,z-.05,.36,.33,.15,'#151e23');m.box(-.16,dash-.10,z-.14,.30,.23,.015,'#36545e',.65);for(let i=0;i<3;i++)m.box(-.16,dash-.07+i*.05,z-.15,.23,.013,.008,'#92c4c6',.4);
 m.box(0,.29,-.13,.24,.21,.65,'#353a3b');m.box(0,.50,.02,.15,.035,.16,'#bfc4bc',-.3);
 const swx=w*.23,swy=dash+.025,swz=.16;torusZ(m,swx,swy,swz,.19,.026,'#25282a');m.box(swx,swy-.045,swz-.02,.35,.075,.05,'#383c40');m.box(swx,swy-.18,swz-.02,.065,.16,.05,'#383c40');m.box(swx,swy-.07,swz-.04,.12,.14,.08,trim);
 // RC4.1: stitched leather, ambient strips and metallic air vents.
 for(const s of [-1,1]){
  m.box(s*w*.42,dash-.085,-.04,.018,.018,l*.32,'#d6a86e',.65);
  for(let i=0;i<7;i++)m.box(s*w*.40,seat+.19,-.80+i*.065,.43,.009,.012,'#d4b28e');
  for(let i=0;i<4;i++)m.box(s*w*.31,dash-.015+i*.018,z-.18,.17,.008,.018,'#a2afb1',-.35);
 }
 m.box(0,.51,-.24,.11,.025,.11,'#89969b',-.4);
 // side mirrors, rear view mirror and slim A-pillars
 for(const s of [-1,1]){m.box(s*w*.47,dash+.03,.63,.055,h*.34,.055,'#262e32');m.box(s*w*.56,dash+.04,.60,.25,.10,.15,c.color,-.4);m.box(s*w*.56,dash+.055,.52,.23,.075,.012,'#8ba4a7',-.45);}
 m.box(0,h*.93,.48,.30,.09,.045,'#2d3335');m.box(0,h*.94,.45,.26,.055,.015,'#8a9b9e',-.4);
 return m;
}
export function makePoliceCar(c){const m=makeCar({...c,color:'#e6e7e2',rim:'silver'});m.box(0,c.height+.04,-.26,.94,.085,.29,'#25384b');m.box(-.27,c.height+.12,-.26,.42,.13,.24,'#1658e7',1);m.box(.27,c.height+.12,-.26,.42,.13,.24,'#ef3738',1);for(const s of [-1,1])m.box(s*c.width*.49,.48,0,.035,.11,c.length*.34,'#315b80');return m;}
export function makeInteriorRoom(room){const m=new Mesh(),w=room.bounds.maxX-room.bounds.minX,d=room.bounds.maxZ-room.bounds.minZ;m.box(0,-.16,0,w,.16,d,'#bbb1a2',-.16);m.box(0,4.0,0,w,.15,d,'#d7cdb9');
 for(let x=-w/2;x<w/2;x+=2)for(let z=-d/2;z<d/2;z+=2)m.box(x+1,.002,z+1,1.96,.008,1.96,(Math.floor(x/2)+Math.floor(z/2))%2?'#b9ae9d':'#c6baaa',-.25);
 for(const b of room.buildings){m.box(b.x,0,b.z,b.w,b.h,b.d,b.color,b.h<1?-.3:0);}
 for(let x=-w/2+2;x<=w/2-2;x+=4){m.box(x,3.8,0,.08,.2,d-2,'#394143');m.box(x,3.75,0,.07,.04,d-2,'#fff0c1',.9);}
 if(room.room==='lounge'){m.box(0,1.1,-8,6,.12,1.3,'#c6a575',-.3);m.box(0,1.55,-9.6,6,1.65,.18,'#2f3f42');for(let i=-2;i<=2;i++)m.box(i*.95,1.68,-9.48,.65,1.12,.10,'#b9a375',.25);for(let x of [-5,5]){m.box(x,.45,2,2.8,.47,.8,'#a9855e');m.box(x,.87,2.32,2.8,.55,.18,'#b18d68');m.box(x,.3,0,1.8,.09,.8,'#6d6255',-.2);}}else{for(let x of [-4,0,4])m.box(x,.035,-2,2.6,.083,5.4,'#586260');}
 return m;}
export function makePerson(variant=0){const shirts=['#263e4d','#8b604b','#63735d','#b2a893','#5b5269'],shirt=shirts[variant%shirts.length];const m=new Mesh();m.box(0,.82,0,.49,.59,.30,shirt);m.ball(0,1.56,0,.17,.22,.16,'#c6a085');m.ball(0,1.69,-.02,.18,.12,.17,'#372e2c');for(let s of [-1,1]){m.box(s*.17,.08,0,.19,.75,.19,'#283034');m.box(s*.17,.02,.07,.21,.10,.31,'#151c22');m.box(s*.31,.73,0,.15,.58,.17,shirt);}return m;}
export function makeMarker(){const m=new Mesh();for(let i=0;i<40;i++){const a=i*Math.PI/20,b=(i+1)*Math.PI/20;let p=(r,t)=>[r*Math.cos(t),.1,r*Math.sin(t)];m.quad(p(5,a),p(5,b),p(4.5,b),p(4.5,a),'#f4bd65',1);}m.cyl(0,.15,0,.08,4.6,'#ffd989',8);m.ball(0,4.6,0,.44,.44,.44,'#ffd889');return m;}
function perspective(fovy,aspect,near,far){const f=1/Math.tan(fovy/2),nf=1/(near-far);return new Float32Array([f/aspect,0,0,0,0,f,0,0,0,0,(far+near)*nf,-1,0,0,2*far*near*nf,0]);}
function lookAt(eye,target){const z=norm(sub(eye,target)),x=norm(cross([0,1,0],z)),y=cross(z,x);return new Float32Array([x[0],y[0],z[0],0,x[1],y[1],z[1],0,x[2],y[2],z[2],0,-dot(x,eye),-dot(y,eye),-dot(z,eye),1]);}
function mul(a,b){let o=new Float32Array(16);for(let c=0;c<4;c++)for(let r=0;r<4;r++)for(let k=0;k<4;k++)o[c*4+r]+=a[k*4+r]*b[c*4+k];return o;}
export class Renderer{
 constructor(canvas){const g=canvas.getContext('webgl',{antialias:true,alpha:false,preserveDrawingBuffer:true});if(!g)throw Error('WebGL no disponible. Activa la aceleración gráfica del navegador.');this.g=g;this.canvas=canvas;
 const vs=`attribute vec3 pos;attribute vec3 normal;attribute vec3 col;attribute float emit;uniform mat4 vp;uniform vec3 offset;uniform vec2 rot;uniform highp vec3 eye;uniform float light;varying vec3 color;varying highp vec3 worldPos;varying float glow;void main(){vec3 p=vec3(pos.x*rot.x+pos.z*rot.y,pos.y,-pos.x*rot.y+pos.z*rot.x)+offset;vec3 n=vec3(normal.x*rot.x+normal.z*rot.y,normal.y,-normal.x*rot.y+normal.z*rot.x);float diffuse=.56+.44*abs(dot(n,normalize(vec3(-.6,.9,-.35))));vec3 halfDir=normalize(normalize(eye-p)+normalize(vec3(-.65,.9,-.35)));float shine=pow(abs(dot(n,halfDir)),16.)*max(0.,-emit)*.55;float rim=pow(1.-abs(dot(n,normalize(eye-p))),3.)*max(0.,-emit)*.10;color=col*mix(diffuse*light,1.0,max(0.,emit)*.70)+vec3(shine+rim)*light*vec3(1.,.92,.8);worldPos=p;glow=emit;gl_Position=vp*vec4(p,1.0);}`;
 const fs=`precision highp float;uniform vec3 fogCol;uniform float fogDensity;varying vec3 color;uniform highp vec3 eye;varying highp vec3 worldPos;varying float glow;void main(){float f=1.-exp(-length((worldPos-eye)*.001)*(fogDensity*1000.));float noise=fract(sin(dot(floor(mod(worldPos,16.)*7.),vec3(12.9898,78.233,37.719)))*15731.743);vec3 shaded=color*(mix(.965, .994, clamp(-glow,0.,1.))+mix(.07,.012,clamp(-glow,0.,1.))*noise);gl_FragColor=vec4(mix(shaded,fogCol,clamp(f,0.,.94)),1.0);}`;
 const sh=(src,type)=>{const s=g.createShader(type);g.shaderSource(s,src);g.compileShader(s);if(!g.getShaderParameter(s,g.COMPILE_STATUS))throw Error(g.getShaderInfoLog(s));return s;};
 const program=g.createProgram(),precision=g.getShaderPrecisionFormat?.(g.FRAGMENT_SHADER,g.HIGH_FLOAT)?.precision,shaderSource=src=>precision===0?src.replaceAll('highp','mediump'):src;g.attachShader(program,sh(shaderSource(vs),g.VERTEX_SHADER));g.attachShader(program,sh(shaderSource(fs),g.FRAGMENT_SHADER));g.linkProgram(program);if(!g.getProgramParameter(program,g.LINK_STATUS))throw Error(g.getProgramInfoLog(program));g.useProgram(program);this.a=['pos','normal','col','emit'].map(n=>g.getAttribLocation(program,n));this.u=Object.fromEntries(['vp','offset','rot','eye','light','fogCol','fogDensity'].map(n=>[n,g.getUniformLocation(program,n)]));g.enable(g.DEPTH_TEST);g.depthFunc(g.LEQUAL);this.program=program;
 }
 upload(mesh){const g=this.g,b=g.createBuffer();g.bindBuffer(g.ARRAY_BUFFER,b);g.bufferData(g.ARRAY_BUFFER,new Float32Array(mesh.v),g.STATIC_DRAW);return {buffer:b,count:mesh.v.length/10};}
 remove(mesh){if(mesh)this.g.deleteBuffer(mesh.buffer);}
 begin(eye,target,night,fog,quality){const g=this.g,cv=this.canvas,ratio=Math.min(devicePixelRatio,1.75)*quality,w=Math.max(1,Math.round(cv.clientWidth*ratio)),h=Math.max(1,Math.round(cv.clientHeight*ratio));if(cv.width!==w||cv.height!==h){cv.width=w;cv.height=h;}g.viewport(0,0,w,h);const dusk=4*night*(1-night);const sky=[.64-.55*night+.13*dusk,.76-.65*night-.08*dusk,.82-.59*night-.10*dusk];g.clearColor(...sky,1);g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);g.uniformMatrix4fv(this.u.vp,false,mul(perspective(62*radians,w/h,.085,1800),lookAt(eye,target)));g.uniform3fv(this.u.eye,eye);g.uniform1f(this.u.light,1-.72*night);g.uniform3fv(this.u.fogCol,sky);g.uniform1f(this.u.fogDensity,.00135+fog*.009);}
 draw(m,x=0,y=0,z=0,h=0){const g=this.g;g.bindBuffer(g.ARRAY_BUFFER,m.buffer);let off=0;for(let i=0;i<4;i++){const n=i===3?1:3;g.enableVertexAttribArray(this.a[i]);g.vertexAttribPointer(this.a[i],n,g.FLOAT,false,40,off);off+=n*4;}g.uniform3f(this.u.offset,x,y,z);g.uniform2f(this.u.rot,Math.cos(h),Math.sin(h));g.drawArrays(g.TRIANGLES,0,m.count);}
}

export function makeSignal(green){const m=new Mesh();m.cyl(0,.04,0,.065,2.65,'#47504d',8);m.box(0,2.55,0,.32,.78,.26,'#242c30');for(const [i,col] of ['#ee3939','#d9a83b','#38e080'].entries()){const active=green?i===2:i===0;m.box(0,3.10-i*.23,-.15,.19,.17,.045,active?col:'#414747',active?1:0);}return m;}
