extends RefCounted
## Exact triangle partition for a DEM shell. The geometry is never resampled.
## Assign each intact triangle to one sector and select by actual AABB overlap.
## Only local static bodies are present in the physics world.
const SECTOR_SIZE:=114.16 # 4 DEM cells; use exact original triangle boundaries.
const KEEP_RADIUS:=140.0
var triangles:=0
var sectors:Dictionary={}
var bounds:Dictionary={}
var bodies:Dictionary={}
var shape_cache:Dictionary={}
var last_cell:=Vector2i(99999,99999)
var parent:Node
func build(faces:PackedVector3Array)->bool:
	if faces.size()%3!=0:return false
	for i in range(0,faces.size(),3):
		var a:=faces[i]
		var b:=faces[i+1]
		var c:=faces[i+2]
		if not a.is_finite() or not b.is_finite() or not c.is_finite():return false
		var centre:=(a+b+c)/3.0
		var key:=Vector2i(floori(centre.x/SECTOR_SIZE),floori(centre.z/SECTOR_SIZE))
		if not sectors.has(key):
			sectors[key]=PackedVector3Array()
			bounds[key]=AABB(a,Vector3.ZERO)
		var current:PackedVector3Array=sectors[key]
		current.append(a)
		current.append(b)
		current.append(c)
		sectors[key]=current
		var box:AABB=bounds[key]
		bounds[key]=box.expand(a).expand(b).expand(c)
		triangles+=1
	return triangles>0
func active_faces()->int:
	var sum:=0
	for key in bodies:sum+=sectors[key].size()/3
	return sum
func update(at:Vector3,force:=false)->void:
	if not is_instance_valid(parent):return
	var cell:=Vector2i(floori(at.x/SECTOR_SIZE),floori(at.z/SECTOR_SIZE))
	if cell==last_cell and not force:return
	last_cell=cell
	# Cover the entire current cell plus a halo. Crossing its boundary cannot
	# reach an unloaded triangle before we update on the next physics step.
	var lo:=Vector2(cell)*SECTOR_SIZE-Vector2.ONE*KEEP_RADIUS
	var hi:=Vector2(cell+Vector2i.ONE)*SECTOR_SIZE+Vector2.ONE*KEEP_RADIUS
	var want:Dictionary={}
	for key in bounds:
		var box:AABB=bounds[key]
		if box.end.x<lo.x or box.position.x>hi.x or box.end.z<lo.y or box.position.z>hi.y:continue
		want[key]=true
		if bodies.has(key):continue
		var body:=StaticBody3D.new()
		body.name="DEMSector_%d_%d"%[key.x,key.y]
		var collider:=CollisionShape3D.new()
		var shell:ConcavePolygonShape3D=shape_cache.get(key)
		if shell==null:
			shell=ConcavePolygonShape3D.new()
			shell.set_faces(sectors[key])
			shell.backface_collision=true
			shape_cache[key]=shell
		collider.shape=shell
		body.add_child(collider)
		parent.add_child(body)
		bodies[key]=body
	for key in bodies.keys():
		if want.has(key):continue
		var old:StaticBody3D=bodies[key]
		old.collision_layer=0
		old.collision_mask=0
		old.queue_free()
		bodies.erase(key)
		shape_cache.erase(key)
func dispose()->void:
	for body in bodies.values():
		if is_instance_valid(body):body.queue_free()
	bodies.clear()
	shape_cache.clear()
