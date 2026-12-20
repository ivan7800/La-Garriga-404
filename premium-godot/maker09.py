"""Regenerate the original body library with blender -b --python maker09.py."""
import bpy, bmesh, os

def loft(rows, material=0):
    start=len(verts)
    n=len(rows[0])
    for row in rows:
        verts.extend((x,-z,y) for x,y,z in row)
    def face(indices):
        faces.append([start+i for i in indices])
        ids.append(material)
    end=(len(rows)-1)*n
    face(range(n))
    face(range(end,end+n))
    for j in range(0,end,n):
        for i in range(n):
            a,b=j+i,j+(i+1)%n
            face([a,b,b+n,a+n])

def bar(x,y,z,w,h,d,m):
    loft([[(x+i*w/2,y+j*h/2,t) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
          for t in (z-d/2,z+d/2)],m)

def profile(z,w,low,top):
    half=[(.88*w,low),(.98*w,low+.058),(w,top-.097),(.967*w,top-.042),(.84*w,top-.01),(.55*w,top)]
    return [(x,y,z) for x,y in half]+[(-x,y,z) for x,y in reversed(half)]

for k,(name,a,b,c,d,h) in enumerate([
    ('urbana',-1.42,-.57,1.33,1.95,.94),
    ('berlina',-1.3,-.48,.86,1.64,.96),
    ('gt',-1.24,-.24,.57,1.66,.86),
    ('suv',-1.51,-.89,1.62,2.01,.99),
    ('pickup',-1.48,-.91,.16,.41,1.02)]):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    verts,faces,ids=[],[],[]
    loft([profile(z,w,.29,h+dh) for z,w,dh in [
        (-2.18,.74,-.155),(-2.06,.87,-.104),(-1.5,.92,-.038),
        (-.93,.915,0),(.26,.901,.012),(1.4,.93,.068),(2.05,.89,.053),(2.18,.81,.005)]])
    loft([profile(z,w,.215,.395) for z,w in [(-2.19,.776),(-1.94,.901),(1.92,.91),(2.19,.82)]],2)
    loft([[(s*x,y,z) for s in (1,-1) for x,y in ([(w,h-.09),(w-.035,top-.04),(.62,top)] if s==1 else [(.62,top),(w-.035,top-.04),(w,h-.09)])]
          for z,w,top in [(a,.804,h+.02),(b,.708,1.40),(c,.706,1.405),(d,.8,h+.083)]],1)
    loft([profile(z,w,1.357,t) for z,w,t in [(b-.08,.68,1.455),(b+.2,.701,1.49),(c-.14,.706,1.49),(c+.06,.674,1.454)]])
    bar(0,.52,-2.16,1.15,.236,.065,2)
    for i in range(3):bar(0,.445+i*.071,-2.196,1.05,.014,.014,3)
    bar(0,h-.154,2.172,1.62,.175,.038,2)
    bar(0,.55,2.196,.51,.133,.02,4)
    for i in range(7):bar((i-3)*.06,.55,2.209,.027,.077,.009,2)
    for s in (-1,1):
        for z1,z2,t in [(a,b,.052),(d,c,.112)]:
            loft([[(s*(x+i*.04),y,z+j*t) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
                  for z,x,y in [(z1,.79,h-.012),(z2,.672,1.43)]])
        bar(.747*s,1.17,(b+c)/2,.084,.48,.078,2)
        bar(.819*s,h-.01,(a+d)/2,.034,.033,d-a,3)
        bar(.913*s,h+.075,a+.39,.238,.098,.155,0)
        bar(.914*s,h+.076,a+.47,.212,.074,.012,1)
        bar(.91*s,h-.13,.12,.026,.034,.214,3)
        bar(.57*s,h-.193,-2.15,.43,.09,.08,4)
        bar(.58*s,h-.135,2.195,.438,.08,.028,5)
        bar(.743*s,h-.204,2.195,.112,.098,.027,5)
        bar(.602*s,.314,2.185,.202,.084,.069,3)
        if k==3:bar(.57*s,1.515,(b+c)/2,.06,.08,c-b,2)
        if k==4:bar(.825*s,h+.083,1.27,.12,.16,1.67,0)
    if k==4:
        bar(0,h+.075,1.24,1.54,.026,1.58,2)
        bar(0,h+.074,2.071,1.62,.14,.08,0)
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    for label,col,metal,rough in [('Paint',(.05,.24,.31),.44,.24),('Glass',(.022,.058,.086),.53,.125),
        ('Trim',(.011,.016,.02),.16,.5),('Alloy',(.47,.52,.56),.78,.24),
        ('Ivory',(.91,.929,.84),.1,.24),('Ruby',(.83,.012,.008),.18,.21)]:
        mat=bpy.data.materials.new(label)
        mat.use_nodes=True
        shader=mat.node_tree.nodes.get('Principled BSDF')
        for key,val in [('Base Color',(*col,1)),('Metallic',metal),('Roughness',rough)]:
            shader.inputs[key].default_value=val
        mesh.materials.append(mat)
    for face,mid in zip(mesh.polygons,ids):face.material_index=mid
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.export_scene.gltf(filepath=os.path.abspath('art/'+name+'.glb'),export_format='GLB',export_animations=False)
