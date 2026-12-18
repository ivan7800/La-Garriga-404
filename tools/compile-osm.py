"""Compile OSM API XML tiles into compact game geometry, retaining attribution/source IDs.
Usage: python tools/compile-osm.py path/to/osm-directory
"""
import sys, pathlib, xml.etree.ElementTree as ET, json, math, hashlib, collections
root=pathlib.Path(__file__).resolve().parents[1]
src=pathlib.Path(sys.argv[1])
elements={}
sources=[]
for p in sorted(src.glob('*.osm')):
 raw=p.read_bytes(); tree=ET.fromstring(raw); assert tree.tag=='osm'
 sources.append({'file':p.name,'sha256':hashlib.sha256(raw).hexdigest(),'bounds':tree.find('bounds').attrib if tree.find('bounds') is not None else {}})
 for e in tree:
  if e.tag in ('node','way','relation'):elements[e.tag,e.get('id')]=e
lat0,lon0=41.685,2.2866
def proj(lat,lon):return {'x':round((float(lon)-lon0)*83100,2),'z':round(-(float(lat)-lat0)*111195,2)}
def tags(e):return {t.get('k'):t.get('v') for t in e.findall('tag')}
def at(p):return -1000<=p['x']<=1200 and -1400<=p['z']<=1050
nodes={k[1]:proj(e.get('lat'),e.get('lon')) for k,e in elements.items() if k[0]=='node'}
def length(a,b):return math.hypot(a['x']-b['x'],a['z']-b['z'])
def point(g):return {'x':round(sum(x['x'] for x in g)/len(g),2),'z':round(sum(x['z'] for x in g)/len(g),2)}
def bounds(g):return [min(p['x'] for p in g),max(p['x'] for p in g),min(p['z'] for p in g),max(p['z'] for p in g)]
def clamp(x,a,b):return max(a,min(b,x))
def num(x,default):
 try:return float(str(x).split(' ')[0].replace(',','.'))
 except:return default
palette=['#d7c6ad','#e3c9b0','#cab39c','#d9d4c3','#dcc3a2','#c6ad96','#d6d3bc','#b8c5bb','#c6b9b0']
roads=[];paths=[];buildings=[];water=[];rails=[];trees=[];areas=[];places=[];seen=set()
def place(name,p,kind='poi',osm=None):
 if not name or not at(p):return
 key=(name.casefold(),round(p['x']/10),round(p['z']/10))
 if key in seen:return
 seen.add(key);places.append(dict(name=name[:100],**p,kind=kind,osmId=osm))
for (typ,oid),e in elements.items():
 t=tags(e)
 if typ=='node':
  p=nodes[oid]
  if not at(p):continue
  if t.get('natural')=='tree':trees.append(dict(**p,h=round(clamp(num(t.get('height'),5.5),3,14),2)))
  if t.get('name') and any(k in t for k in ('amenity','tourism','historic','railway','place','leisure','shop','public_transport')):place('Can Raspall · equipament municipal' if t.get('old_name')=='Can Raspall' else t['name'],p,t.get('tourism') or t.get('amenity') or t.get('railway') or 'poi',oid)
 elif typ=='way':
  ids=[n.get('ref') for n in e.findall('nd') if n.get('ref') in nodes]; g=[nodes[n] for n in ids]
  if len(g)<2:continue
  hw=t.get('highway')
  if hw and hw not in ('motorway','proposed','construction','raceway','abandoned','platform','corridor'):
   foot=hw in ('steps','path','footway','pedestrian','cycleway','bridleway')
   wid=clamp(num(t.get('width'),{'primary':10,'secondary':9,'tertiary':8,'residential':6.8,'service':4.5,'living_street':5.5,'track':4,'unclassified':6}.get(hw,3 if foot else 6)),2,16)
   for j,(a,b) in enumerate(zip(g,g[1:])):
    if at(a) and at(b) and length(a,b)>.6:
     seg=dict(a=a,b=b,width=wid,name=t.get('name','Vía sin nombre'),kind=hw,way=oid,na=ids[j],nb=ids[j+1],oneway=t.get('oneway') in ('yes','1','true'),bridge=t.get('bridge')=='yes')
     if t.get('oneway')=='-1':seg.update(a=b,b=a,na=ids[j+1],nb=ids[j],oneway=True)
     (paths if foot else roads).append(seg)
  if t.get('railway')=='rail':
   for a,b in zip(g,g[1:]):
    if at(a) and at(b):rails.append(dict(a=a,b=b))
  if t.get('waterway')=='river':
   for a,b in zip(g,g[1:]):
    l=length(a,b)
    if at(a) and at(b) and l>1:
     mid=point([a,b]);dx=(b['z']-a['z'])/l*6;dz=-(b['x']-a['x'])/l*6
     outline=[{'x':round(a['x']+dx,2),'z':round(a['z']+dz,2)},{'x':round(b['x']+dx,2),'z':round(b['z']+dz,2)},{'x':round(b['x']-dx,2),'z':round(b['z']-dz,2)},{'x':round(a['x']-dx,2),'z':round(a['z']-dz,2)}]
     x0,x1,z0,z1=bounds(outline);water.append(dict(**mid,w=x1-x0,d=z1-z0,outline=outline))
  if len(g)>=4 and ids[0]==ids[-1] and all(at(p) for p in g) and (t.get('leisure') in ('park','garden','pitch','recreation_ground') or t.get('landuse') in ('grass','forest','meadow','orchard','farmland','vineyard','recreation_ground') or t.get('natural') in ('wood','scrub','grassland')):
   poly=g[:-1];ap=point(poly);x0,x1,z0,z1=bounds(poly)
   if len(poly)<=220 and (x1-x0)*(z1-z0)>20:areas.append(dict(**ap,outline=poly,kind=t.get('leisure') or t.get('landuse') or t.get('natural'),osmId=oid))
  if t.get('building') and len(g)>=4 and ids[0]==ids[-1]:
   g=g[:-1]; x0,x1,z0,z1=bounds(g);w,d=x1-x0,z1-z0
   if len(g)<3 or not all(at(p) for p in g) or w<1.6 or d<1.6 or w>180 or d>180:continue
   x,z=round((x0+x1)/2,2),round((z0+z1)/2,2); color=palette[int(oid)%len(palette)];level=num(t.get('building:levels'),2 if t.get('building') not in ('garage','shed','roof','industrial') else 1);h=clamp(num(t.get('height'),level*3.1),2.3,30)
   b=dict(x=x,z=z,w=round(w,2),d=round(d,2),h=round(h,2),color=color,roof=t.get('roof:shape') not in ('flat',) and t.get('building') not in ('industrial','roof','garage'),outline=g,osmId=oid,style='church' if t.get('building')=='church' else 'urban',estimatedHeight='height' not in t)
   if t.get('name'):
    label='Església de la Doma' if oid=='1025224407' else t['name'];b['name']=label;place(label,{'x':x,'z':z},t.get('amenity') or 'building',oid)
   buildings.append(b)
  elif t.get('name') and any(k in t for k in ('tourism','amenity','leisure','historic','place')):place(t['name'],point(g),t.get('tourism') or t.get('amenity') or 'poi',oid)
# Associate only named real POIs with nearest mapped footprint. Architectural details interpreted, not surveyed.
landmarks=[('Torre Iris','villa'),('Casa Barbey','villa'),('Església de la Doma','church'),('Església de Sant Esteve','church'),('Ajuntament de la Garriga','townhall'),('Can Raspall · equipament municipal','villa'),('Cine Alhambra','cinema'),('Gran Hotel Balneari Blancafort','hotel'),('Refugi Antiaeri de l\'Estació de la Garriga','historic'),('Plaça del Silenci','square')]
keyplaces=[]
for label,style in landmarks:
 p=next((x for x in places if x['name'].casefold()==label.casefold()),None)
 if not p:continue
 p['landmark']=True;p['style']=style;keyplaces.append(p)
 if style not in ('square','historic'):
  b=min(buildings,key=lambda b:length(b,p),default=None)
  if b and length(b,p)<max(30,min(55,max(b['w'],b['d']))):
   b['style']=style;b['landmark']=label
# Add centrepoint street names once as searchable POIs, not fake building locations.
streets={}
for r in roads:
 if r['name']!='Vía sin nombre':streets.setdefault(r['name'],[]).append(r)
for name,rs in streets.items():r=rs[len(rs)//2];place(name,point([r['a'],r['b']]),'street',r['way'])
# keep sidewalks populated: only procedural decorative trees in separate field, not OSM tree data.
sp_candidates=[r for r in roads if r['name']=='El Passeig' and length(r['a'],r['b'])>12] or [r for r in roads if r['name']=='Carrer dels Banys' and length(r['a'],r['b'])>12]
r=min(sp_candidates or roads,key=lambda r:abs(point([r['a'],r['b']])['z'])+abs(point([r['a'],r['b']])['x']))
spawn=point([r['a'],r['b']]);spawn['heading']=math.atan2(r['b']['x']-r['a']['x'],r['b']['z']-r['a']['z'])
data=dict(type='osm',label='La Garriga · cartografía OSM real',bounds=dict(minX=-1000,maxX=1200,minZ=-1400,maxZ=1050),roads=roads,paths=paths,buildings=buildings,trees=trees,places=places,water=water,areas=areas,rails=rails,spawn=spawn,meta=dict(origin=[lat0,lon0],source='OpenStreetMap API 0.6',date='2026-12-18',tileCount=len(sources),streetCount=len(streets),landmarks=[p['name'] for p in keyplaces],attribution='© OpenStreetMap contributors · ODbL 1.0'))
(root/'src/map-data.mjs').write_text('export const REAL_MAP='+json.dumps(data,ensure_ascii=False,separators=(',',':'))+';\n',encoding='utf8')
(root/'OSM-SOURCE.json').write_text(json.dumps({'source':'https://api.openstreetmap.org/api/0.6/map','license':'https://www.openstreetmap.org/copyright','dates':'2026-12-18','tiles':sources,'counts':{k:len(data[k]) for k in ('roads','paths','buildings','trees','places','water','rails','areas')},'meta':data['meta']},indent=2,ensure_ascii=False))
print(data['meta'],{k:len(data[k]) for k in ('roads','paths','buildings','trees','places','water','rails','areas')},'spawn',spawn)
