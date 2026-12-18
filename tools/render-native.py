"""Linux EGL/GLES native evidence renderer; not a browser. Requires numpy, Pillow, Mesa GLES."""
import ctypes as C,numpy as np,math,json,re,sys,pathlib
from PIL import Image
root=pathlib.Path(__file__).resolve().parents[1];d=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else '/tmp/lg404-native')
E=C.CDLL('libEGL.so.1');G=C.CDLL('libGLESv2.so.2')
def bind(lib,name,restype,*argtypes):
 f=getattr(lib,name);f.restype=restype;f.argtypes=argtypes;return f
i=C.c_int;u=C.c_uint;p=C.c_void_p;f=C.c_float;s=C.c_char_p
disp=bind(E,'eglGetPlatformDisplay',p,u,p,p)(0x31DD,None,None)
a,b=i(),i();assert bind(E,'eglInitialize',u,p,p,p)(disp,C.byref(a),C.byref(b))
assert bind(E,'eglBindAPI',u,u)(0x30A0)
attrs=(i*15)(0x3033,1,0x3040,4,0x3024,8,0x3023,8,0x3022,8,0x3025,24,0x3038,0,0)
cfg=p();n=i();assert bind(E,'eglChooseConfig',u,p,p,p,i,p)(disp,attrs,C.byref(cfg),1,C.byref(n)) and n.value
W,H=1280,720
surf=bind(E,'eglCreatePbufferSurface',p,p,p,p)(disp,cfg,(i*5)(0x3057,W,0x3056,H,0x3038));assert surf
ctx=bind(E,'eglCreateContext',p,p,p,p,p)(disp,cfg,None,(i*3)(0x3098,2,0x3038));assert ctx
assert bind(E,'eglMakeCurrent',u,p,p,p,p)(disp,surf,surf,ctx)
def gl(name,ret,*args):return bind(G,'gl'+name,ret,*args)
src=(root/'src/render.mjs').read_text();vs=re.search(r'const vs=`(.*?)`;',src,re.S).group(1).encode();fs=re.search(r'const fs=`(.*?)`;',src,re.S).group(1).encode()
def shader(src,typ):
 sh=gl('CreateShader',u,u)(typ);st=s(src);gl('ShaderSource',None,u,i,p,p)(sh,1,C.byref(st),None);gl('CompileShader',None,u)(sh);ok=i();gl('GetShaderiv',None,u,u,p)(sh,0x8B81,C.byref(ok));log=C.create_string_buffer(4096);gl('GetShaderInfoLog',None,u,i,p,p)(sh,4096,None,log);assert ok.value,log.value;return sh
pr=gl('CreateProgram',u)()
for sh in [shader(vs,0x8B31),shader(fs,0x8B30)]:gl('AttachShader',None,u,u)(pr,sh)
gl('LinkProgram',None,u)(pr);ok=i();gl('GetProgramiv',None,u,u,p)(pr,0x8B82,C.byref(ok));log=C.create_string_buffer(4096);gl('GetProgramInfoLog',None,u,i,p,p)(pr,4096,None,log);assert ok.value,log.value
gl('UseProgram',None,u)(pr);gl('Enable',None,u)(0x0B71);gl('DepthFunc',None,u)(0x0203)
loc=lambda name:gl('GetUniformLocation',i,u,s)(pr,name.encode())
def uni3(name,v):gl('Uniform3f',None,i,f,f,f)(loc(name),*v)
def uni1(name,v):gl('Uniform1f',None,i,f)(loc(name),v)
def normalized(x):return x/np.linalg.norm(x)
def vp(eye,target):
 z=normalized(np.array(eye)-np.array(target));x=normalized(np.cross([0,1,0],z));y=np.cross(z,x);mat=np.eye(4);mat[:3,:3]=np.array([x,y,z]);mat[:3,3]=-mat[:3,:3]@np.array(eye)
 F=1/math.tan(62*math.pi/360);near=.085;far=1800;proj=np.array([[F/(W/H),0,0,0],[0,F,0,0],[0,0,(far+near)/(near-far),2*far*near/(near-far)],[0,0,-1,0]])
 return np.ascontiguousarray((proj@mat).T,dtype=np.float32)
def load(name):
 data=np.fromfile(d/(name+'.bin'),dtype=np.float32);vb=u();gl('GenBuffers',None,i,p)(1,C.byref(vb));gl('BindBuffer',None,u,u)(0x8892,vb);gl('BufferData',None,u,C.c_ssize_t,p,u)(0x8892,data.nbytes,data.ctypes.data,0x88E4);return vb,data.size//10
def draw(mesh,offset=(0,0,0),heading=0):
 vb,n=mesh;gl('BindBuffer',None,u,u)(0x8892,vb);off=0
 for name,size in [('pos',3),('normal',3),('col',3),('emit',1)]:
  at=gl('GetAttribLocation',i,u,s)(pr,name.encode());gl('EnableVertexAttribArray',None,u)(at);gl('VertexAttribPointer',None,u,i,u,C.c_ubyte,i,p)(at,size,0x1406,0,40,off);off+=size*4
 uni3('offset',offset);gl('Uniform2f',None,i,f,f)(loc('rot'),math.cos(heading),math.sin(heading));gl('DrawArrays',None,u,i,i)(4,0,n)
def begin(eye,target,night=0,fog=0):
 sky=[.64-.55*night,.76-.65*night,.82-.59*night];gl('Viewport',None,i,i,i,i)(0,0,W,H);gl('ClearColor',None,f,f,f,f)(*sky,1);gl('Clear',None,u)(0x4100)
 mat=vp(eye,target);gl('UniformMatrix4fv',None,i,i,C.c_ubyte,p)(loc('vp'),1,0,mat.ctypes.data);uni3('eye',eye);uni3('fogCol',sky);uni1('light',1-.72*night);uni1('fogDensity',.00135+fog*.009)
def snap(file):
 arr=np.zeros((H,W,4),dtype=np.uint8);gl('ReadPixels',None,i,i,i,i,u,u,p)(0,0,W,H,0x1908,0x1401,arr.ctypes.data);Image.fromarray(arr[::-1]).convert('RGB').save(root/'evidence'/file)
meta=json.loads((d/'meta.json').read_text());v=meta['spawn'];x,z,heading=v['x'],v['z'],v['heading'];sn,co=math.sin(heading),math.cos(heading)
world=load('world');car=load('car0');cockpit=load('cockpit0');person=load('person');police=load('police')
begin([x-sn*8.1,3.55,z-co*8.1],[x+sn*4,1,z+co*4]);draw(world);draw(car,(x,.07,z),heading);snap('RC3-OSM-ESCENA-NATIVA.jpg')
eye=[x-sn*.43+co*meta['fleet'][0]['width']*.22,meta['fleet'][0]['height']*.87+.08,z-co*.43-sn*meta['fleet'][0]['width']*.22];begin(eye,[eye[0]+sn*21,eye[1]-.12,eye[2]+co*21]);draw(world);draw(cockpit,(x,.07,z),heading);snap('RC3-CABINA-NATIVA.jpg')
begin([x-21,23,z-25],[x,1,z+7]);draw(world);draw(car,(x,.07,z),heading);snap('RC3-OSM-ELEVADA-NATIVA.jpg')
print('EGL/GLES shader and OSM geometry rendered: 3 views')
