#!/usr/bin/env python3
"""Measure conservative building heights from aligned ICGC MDT/MDTe rasters."""
import argparse, hashlib, json, math, zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from osgeo import gdal, osr
import numpy as np

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()

def compile_heights(mdt, mdte, city, osm):
    ds, es = gdal.Open(str(mdt)), gdal.Open(str(mdte))
    if ds is None or es is None: raise ValueError("Missing ICGC raster")
    expected = osr.SpatialReference(); expected.ImportFromEPSG(25831)
    expected.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
    gt=ds.GetGeoTransform()
    if gt!=es.GetGeoTransform() or (ds.RasterXSize,ds.RasterYSize)!=(es.RasterXSize,es.RasterYSize):
        raise ValueError("Rasters must have identical alignment")
    for d in (ds,es):
        sr=d.GetSpatialRef();sr.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
        if not sr.IsSame(expected) or d.RasterCount!=1: raise ValueError("Expected EPSG:25831")
    if gt[1]!=1 or gt[5]!=-1 or gt[2]!=0 or gt[4]!=0: raise ValueError("Expected north-up 1 m pixels")
    a,b=ds.ReadAsArray(),es.ReadAsArray()
    valid=np.isfinite(a)&np.isfinite(b)
    for arr,d in ((a,ds),(b,es)):
        nodata=d.GetRasterBand(1).GetNoDataValue()
        if nodata is not None: valid &= arr!=nodata
    h=b-a
    valid &= (h>=-1)&(h<50)
    ref=osr.SpatialReference();ref.ImportFromEPSG(4326);ref.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
    trans=osr.CoordinateTransformation(ref,expected)
    data=json.loads(city.read_text())
    ox,oz=data['origin']; lat,lon=data['source']['origin']
    declared=set()
    with zipfile.ZipFile(osm) as z:
        for entry in z.namelist():
            if not entry.endswith('.osm'):continue
            for way in ET.fromstring(z.read(entry)).findall('way'):
                tags={t.get('k'):t.get('v') for t in way.findall('tag')}
                if 'height' in tags or 'building:levels' in tags: declared.add(way.get('id'))
    protected={'920965566','920965567','920965563','920965564','966287500','1134078953','1134103719','87706018'}
    heights={}
    reasons={}
    def reject(k):reasons[k]=reasons.get(k,0)+1
    for building in data['buildings']:
        bid=building['id']
        if bid in declared or bid in protected or building['name'] or building['style'] not in ('urban','industrial') or building['h']!=6.2:
            reject('authored_or_declared');continue
        polygon=[]
        for x,z in building['p']:
            e,n,_=trans.TransformPoint(lon+(x+ox)/83100,lat-(z+oz)/111195)
            polygon.append(((e-gt[0]),(gt[3]-n)))
        points=np.array(polygon)
        x0,y0=np.floor(points.min(axis=0)).astype(int)
        x1,y1=np.ceil(points.max(axis=0)).astype(int)
        if x0<0 or y0<0 or x1>ds.RasterXSize or y1>ds.RasterYSize or x1<=x0 or y1<=y0:
            reject('outside');continue
        yy,xx=np.mgrid[y0:y1,x0:x1];xx=xx+.5;yy=yy+.5
        inside=np.zeros(xx.shape,dtype=bool)
        for i in range(len(points)):
            ax,ay=points[i-1];bx,by=points[i]
            if ay==by:continue
            inside ^= ((ay>yy)!=(by>yy)) & (xx<(bx-ax)*(yy-ay)/(by-ay)+ax)
        samples=h[y0:y1,x0:x1][inside&valid[y0:y1,x0:x1]]
        positive=samples[(samples>=2.5)&(samples<=28)]
        # Avoid narrow, mismatched outlines, roofs demolished since the survey,
        # and raster cells that are predominantly bare ground.
        if len(positive)<6 or len(positive)<0.6*int(inside.sum()):
            reject('low_support');continue
        q25,q50,q75=np.percentile(positive,[25,50,75])
        if q75-q25>5:reject('mixed_heights');continue
        if not 3<=q50<=25:reject('outlier');continue
        heights[bid]={'height':round(float(q50),1),'samples':len(positive),'coverage':round(len(positive)/int(inside.sum()),3)}
    return {'version':1,'source':'ICGC MDT + MDTe LiDAR 1 m 2021–2023','license':'CC BY 4.0','source_hashes':{'mdt':sha(mdt),'mdte':sha(mdte),'city':sha(city),'osm':sha(osm)},'source_resolution_m':1,'canonical_offset':[ox,oz],'total_buildings':len(data['buildings']),'count':len(heights),'excluded':reasons,'heights':heights}

if __name__=='__main__':
    p=argparse.ArgumentParser()
    for arg in ['mdt','mdte','city','osm','output']: p.add_argument(arg,type=Path)
    args=p.parse_args()
    result=compile_heights(args.mdt,args.mdte,args.city,args.osm)
    args.output.write_text(json.dumps(result,ensure_ascii=False,separators=(',',':'))+'\n')
    print(result['count'],'/',result['total_buildings'],result['excluded'])
