#!/usr/bin/env python3
"""Produce a deterministic playable central district from the existing ODbL map."""
import argparse, json, pathlib
p=argparse.ArgumentParser(); p.add_argument('--source',type=pathlib.Path,default=pathlib.Path(__file__).resolve().parents[1]/'src/map-data.mjs'); a=p.parse_args()
s=a.source.read_text(encoding='utf-8'); data=json.loads(s[s.index('{'):s.rindex('}')+1]); origin=data['spawn']; ox,oz=origin['x'],origin['z']
bounds=[-220,220,-260,220]
def point(o):return [round(o['x']-ox,2),round(o['z']-oz,2)]
def inside(pt,margin=0):return bounds[0]-margin<=pt[0]<=bounds[1]+margin and bounds[2]-margin<=pt[1]<=bounds[3]+margin
def segment(r):return [point(r['a']),point(r['b']),r['width'],r['name'],r['kind'],r['way']]
roads=[segment(r) for r in data['roads'] if inside(point(r['a']),25) or inside(point(r['b']),25)]
paths=[segment(r) for r in data['paths'] if inside(point(r['a']),12) or inside(point(r['b']),12)]
buildings=[{'p':[point(v) for v in b['outline']], 'h':b['h'],'c':b['color'],'roof':b['roof'],'id':b['osmId'],'name':b.get('name',''),'style':b.get('style','urban')} for b in data['buildings'] if inside(point(b),30) and len(b.get('outline',[]))>=3]
areas=[{'p':[point(v) for v in b['outline']],'kind':b['kind']} for b in data['areas'] if inside(point(b),30) and len(b.get('outline',[]))>=3]
places=[{'p':point(b),'name':b['name']} for b in data['places'] if inside(point(b)) and b.get('landmark')]
trees=[point(t)+[t['h']] for t in data['trees'] if inside(point(t))]
result={'bounds':bounds,'origin':[ox,oz],'roads':roads,'paths':paths,'buildings':buildings,'areas':areas,'places':places,'trees':trees,'source':data['meta']}
output=pathlib.Path(__file__).resolve().parent/'data/city.json';output.write_text(json.dumps(result,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf-8');print({k:len(result[k]) for k in ['roads','paths','buildings','areas','places','trees']})
