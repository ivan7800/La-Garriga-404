extends RefCounted
# Spatially group unchanged triangles. AABB/frustum culling is performed by
# Godot per mesh; triangles spanning cells remain intact.
const SIZE:=240.0
var builders:Dictionary={}
var triangles:=0
func triangle(a:Vector3,b:Vector3,c:Vector3,col:Color,normal:Vector3)->void:
	var centre:=(a+b+c)/3.0
	var key:=Vector2i(floori(centre.x/SIZE),floori(centre.z/SIZE))
	if not builders.has(key):
		var tool:=SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		builders[key]=tool
	var surface:SurfaceTool=builders[key]
	surface.set_color(col)
	surface.set_normal(normal)
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)
	triangles+=1
func attach(parent:Node3D,material:Material)->Array[MeshInstance3D]:
	var meshes:Array[MeshInstance3D]=[]
	for cell in builders:
		var surface:SurfaceTool=builders[cell]
		surface.index()
		var instance:=MeshInstance3D.new()
		instance.name="Sector_%d_%d"%[cell.x,cell.y]
		instance.mesh=surface.commit()
		instance.material_override=material
		instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(instance)
		meshes.append(instance)
	builders.clear()
	return meshes
