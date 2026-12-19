#!/usr/bin/env python3
"""Produce a deterministic playable central district from the existing ODbL map."""
import argparse, json, pathlib
p=argparse.ArgumentParser(); p.add_argument('--source',type=pathlib.Path,default=pathlib.Path(__file__).resolve().parents[1]/'src/map-data.mjs'); a=p.parse_args()
s=a.source.read_text(encoding='utf-8'); data=json.loads(s[s.index('{'):s.rindex('}')+1]); origin=data['spawn']; ox,oz=origin['x'],origin['z']
bounds=[-850,330,-620,825]
def point(o):return [round(o['x']-ox,2),round(o['z']-oz,2)]
def inside(pt,margin=0):return bounds[0]-margin<=pt[0]<=bounds[1]+margin and bounds[2]-margin<=pt[1]<=bounds[3]+margin
def segment(r):return [point(r['a']),point(r['b']),r['width'],r['name'],r['kind'],r['way']]
roads=[segment(r) for r in data['roads'] if inside(point(r['a']),25) or inside(point(r['b']),25)]
paths=[segment(r) for r in data['paths'] if inside(point(r['a']),12) or inside(point(r['b']),12)]
buildings=[{'p':[point(v) for v in b['outline']], 'h':b['h'],'c':b['color'],'roof':b['roof'],'id':b['osmId'],'name':b.get('name',''),'style':b.get('style','urban')} for b in data['buildings'] if inside(point(b),30) and len(b.get('outline',[]))>=3]
areas=[{'p':[point(v) for v in b['outline']],'kind':b['kind']} for b in data['areas'] if inside(point(b),30) and len(b.get('outline',[]))>=3]
places=[{'p':point(b),'name':b['name']} for b in data['places'] if inside(point(b)) and b.get('landmark')]
trees=[point(t)+[t['h']] for t in data['trees'] if inside(point(t))]
industrial={str(n) for n in [87313939,908948353,*range(1025519004,1025519014),1025519019,*range(1025519022,1025519028),*range(1136811632,1136811649)]}
for b in buildings:
 if b['id'] in industrial:b['style']='industrial'
water=[[point(q) for q in v['outline']] for v in data['water'] if inside(point(v),80)]
rails=[[point(r['a']),point(r['b']),0.13] for r in data['rails'] if inside(point(r['a']),30)]
places.extend([{'name':'Estació de la Garriga','p':[74,-141]},{'name':'El Congost','p':[-444,-162]},{'name':'Zona industrial','p':[-543,607]}])
result={'water':water,'rails':rails,'bounds':bounds,'origin':[ox,oz],'roads':roads,'paths':paths,'buildings':buildings,'areas':areas,'places':places,'trees':trees,'source':data['meta']}
output=pathlib.Path(__file__).resolve().parent/'data/city.json';output.write_text(json.dumps(result,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf-8');print({k:len(result[k]) for k in ['roads','paths','buildings','areas','places','trees']})
