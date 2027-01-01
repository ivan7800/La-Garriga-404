#!/usr/bin/env python3
"""Compile an actual ICGC MDT GeoTIFF to the game's canonical x/z coordinates.
Requires GDAL Python bindings (Debian: python3-gdal). No network on import.
The low-detail landscape is retained, and the playable rectangle is subdivided
2x with a stitched boundary. Heights are metres, encoded in decimetres.
"""
import argparse, hashlib, json, math
from pathlib import Path
from osgeo import gdal, osr
import numpy as np

CELL=28.54
# Inclusive vertex extents, aligned to the original relief geometry.
COARSE=(-75,-47,55,60)
DETAIL=(-31,-23,13,30)
ORIGIN=(2.2866,41.685)
SCALE=(83100,111195)
# prepare_map.py recentres all OSM geometry on the playable spawn.
SPAWN_OFFSET=(95.23,189.0)

def compile_grid(src):
    ds=gdal.Open(str(src))
    if ds is None: raise ValueError('Unreadable elevation raster')
    spatial=ds.GetSpatialRef()
    if spatial is None or ds.RasterCount != 1: raise ValueError('Expected single-band georeferenced MDT')
    spatial.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
    expected=osr.SpatialReference();expected.ImportFromEPSG(25831)
    expected.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
    if not spatial.IsSame(expected): raise ValueError('Expected ETRS89 / UTM31N (EPSG:25831)')
    ref=osr.SpatialReference();ref.ImportFromEPSG(4326);ref.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
    trans=osr.CoordinateTransformation(ref,spatial)
    gt=ds.GetGeoTransform();inv=gdal.InvGeoTransform(gt)
    if inv is None or max(abs(gt[1]),abs(gt[5]))>5.01: raise ValueError('Source resolution must be 5 m or finer')
    pixels=ds.ReadAsArray();nodata=ds.GetRasterBand(1).GetNoDataValue()
    def sample(x,z):
        east,north,_=trans.TransformPoint(ORIGIN[0]+(x+SPAWN_OFFSET[0])/SCALE[0],ORIGIN[1]-(z+SPAWN_OFFSET[1])/SCALE[1])
        px,py=gdal.ApplyGeoTransform(inv,east,north);px-=0.5;py-=0.5
        i,j=math.floor(px),math.floor(py)
        if i<0 or j<0 or i+1>=ds.RasterXSize or j+1>=ds.RasterYSize: raise ValueError(f'Outside raster: {x},{z}')
        patch=pixels[j:j+2,i:i+2]
        if not np.all(np.isfinite(patch)) or (nodata is not None and np.any(patch==nodata)): raise ValueError(f'No valid terrain at {x},{z}')
        fx,fy=px-i,py-j
        metres=float((patch[0,0]*(1-fx)+patch[0,1]*fx)*(1-fy)+(patch[1,0]*(1-fx)+patch[1,1]*fx)*fy)
        if not 0<metres<1800: raise ValueError('Invalid terrain elevation')
        return round(metres*10)
    x0,z0,x1,z1=COARSE
    coarse=[[sample(x*CELL,z*CELL) for x in range(x0,x1+1)] for z in range(z0,z1+1)]
    a,b,c,d=DETAIL
    fine=[[sample((a+x/2)*CELL,(b+z/2)*CELL) for x in range(2*(c-a)+1)] for z in range(2*(d-b)+1)]
    # Preserve exact vertex parity at the coarse/fine seam. Every odd edge
    # vertex lies on the outer cell edge, not at an independent raw sample.
    for z,row in enumerate(fine):
        for x,_ in enumerate(row):
            if x%2==0 and z%2==0: row[x]=coarse[b+z//2-z0][a+x//2-x0]
            elif z in (0,len(fine)-1):
                k=b+z//2-z0; i=a+x//2-x0;row[x]=(coarse[k][i]+coarse[k][i+1])/2
            elif x in (0,len(row)-1):
                k=b+z//2-z0;i=a+x//2-x0;row[x]=(coarse[k][i]+coarse[k+1][i])/2
    return {'version':1,'source':'ICGC MDT LiDAR Catalunya 5 m 2021–2023','source_url':'https://datacloud.icgc.cat/datacloud/model-elevacions-terreny/tif_unzip/model-elevacions-terreny-lidar-catalunya-5m-2021-2023.tif','license':'CC BY 4.0','source_crop_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'canonical_offset':list(SPAWN_OFFSET),'source_resolution_m':abs(gt[1]),'cell':CELL,'coarse_bounds':list(COARSE),'detail_bounds':list(DETAIL),'coarse':coarse,'detail':fine}

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('source',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
    data=compile_grid(a.source)
    a.output.write_text(json.dumps(data,separators=(',',':'),ensure_ascii=False)+'\n')
    print('ICGC: coarse',len(data['coarse'][0]),'x',len(data['coarse']),'detail',len(data['detail'][0]),'x',len(data['detail']), 'origin',data['coarse'][47][75]/10,'m')
