"""Generate closed directed routes on mapped streets, using only the Python stdlib."""
import argparse, heapq, json, math
from pathlib import Path
from collections import defaultdict

root=Path(__file__).resolve().parent
parser=argparse.ArgumentParser()
parser.add_argument('--source',type=Path,default=root.parent/'src/map-data.mjs')
s=parser.parse_args().source.read_text(encoding='utf8')
data=json.loads(s[s.index('{'):s.rindex('}')+1])
city=json.loads((root/'data/city.json').read_text())
graph=defaultdict(dict)
points={}
def local(p):
    return tuple(round(p[k]-o,2) for k,o in zip(('x','z'),city['origin']))
for r in data['roads']:
    a,b=r['na'],r['nb']
    x,y=local(r['a']),local(r['b'])
    if r['width']<5.5 or r['name']=='El Passeig' or math.dist(x,y)<.1: continue
    if any(abs(u)>210 or v< -250 or v>210 for u,v in (x,y)): continue
    points[a],points[b]=x,y
    graph[a][b]=r['name']
    if not r['oneway']: graph[b][a]=r['name']

def circuit(a,b):
    queue=[(0,b,[a,b])]
    visited=set()
    while queue:
        cost,u,path=heapq.heappop(queue)
        if u==a: return path[:-1]
        if u in visited: continue
        visited.add(u)
        for v in graph[u]:
            if u==b and v==a: continue
            heapq.heappush(queue,(cost+math.dist(points[u],points[v]),v,path+[v]))
    return []

rings={}
for a in list(graph):
    for b in graph[a]:
        path=circuit(a,b)
        if not path: continue
        i=path.index(min(path))
        path=path[i:]+path[:i]
        edges=list(zip(path,path[1:]+path[:1]))
        names=sorted({graph[u][v] for u,v in edges})
        length=sum(math.dist(points[u],points[v]) for u,v in edges)
        if len(names)>=2 and length>140:
            rings[tuple(path)]=dict(names=names,meters=round(length),points=[points[n] for n in path])
routes=sorted(rings.values(),key=lambda x:x['meters'])
# Retain the original centre circuits and spread additional traffic across the district.
central=routes[:12]
for r in data["roads"]:
    a,b=r["na"],r["nb"]
    x,y=local(r["a"]),local(r["b"])
    if r["width"]<5.5 or r["name"]=="El Passeig" or math.dist(x,y)<.1:continue
    if any(u< -820 or u>300 or v< -590 or v>800 for u,v in (x,y)):continue
    points[a],points[b]=x,y
    graph[a][b]=r["name"]
    if not r["oneway"]:graph[b][a]=r["name"]
rings={}
for a in list(graph):
    for b in graph[a]:
        path=circuit(a,b)
        if not path: continue
        i=path.index(min(path))
        path=path[i:]+path[:i]
        edges=list(zip(path,path[1:]+path[:1]))
        names=sorted({graph[u][v] for u,v in edges})
        length=sum(math.dist(points[u],points[v]) for u,v in edges)
        if len(names)>=2 and length>140:
            rings[tuple(path)]=dict(names=names,meters=round(length),points=[points[n] for n in path])
routes=sorted(rings.values(),key=lambda x:x['meters'])

def centre(r):
    return tuple(sum(axis)/len(axis) for axis in zip(*r["points"]))
chosen=list(central)
while len(chosen)<24:
    cs=[centre(r) for r in chosen]
    far=max(routes,key=lambda r:min(math.dist(centre(r),v) for v in cs))
    chosen.append(far)
    routes.remove(far)
routes=chosen
for i,r in enumerate(routes): print(i,r['meters'],r['names'])
(root/'data/routes.json').write_text(json.dumps(routes,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf8')
