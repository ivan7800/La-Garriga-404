extends Node3D
# El Passeig. Coordinates in local metres. The median begins at the fork.
const START:=-39
const END:=261
const NAMES:=["FORN DEL PASSEIG","FLORS DEL VALLÈS","LLIBRERIA FONT","CAFÈ DEL NORD"]
var displays:=0
var glass:=StandardMaterial3D.new()
var bulbs:=StandardMaterial3D.new()
var signs:Array[Label3D]=[]
var windows:=SurfaceTool.new()
var c:Node3D
var rain:MultiMeshInstance3D
var halos:=MultiMeshInstance3D.new()
var halo_material:=StandardMaterial3D.new()
var lanterns:=PackedVector3Array()
var lamp_bases:Array[Node3D]=[]
var level:=1
var last_light:=-1.0

static func centre(z:float)->float:
	return z*0.059 if z<50 else 4.1+(z-55.0)*0.057
static func inside(p:Vector3)->bool:
	return p.z>=START and p.z<=END and absf(p.x-centre(p.z))<25
func begin(city:Node3D)->void:
	c=city
	c.add_child(self)
	windows.begin(Mesh.PRIMITIVE_TRIANGLES)
	glass.albedo_texture=preload("res://art/aparadors.jpg")
	glass.emission_enabled=true
	glass.emission_texture=glass.albedo_texture
	glass.emission=Color.WHITE
	glass.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
	glass.roughness=0.28
	glass.cull_mode=BaseMaterial3D.CULL_DISABLED
	bulbs.emission_enabled=true
	bulbs.emission=Color("ffb563")
	bulbs.albedo_color=Color("ffeac2")

const POSTS:=[0,118,244]

static func post(step:int)->Vector3:
	var z:int=POSTS[step]
	return Vector3(centre(z)+(4.08 if z==0 else 2.9),0,z)

func shop(front:Vector3,x:Vector3,n:Vector3,label:Label3D)->void:
	var i:=displays%4
	displays+=1
	signs.append(label)
	label.text=NAMES[i]
	if i==3 and absf(front.z)<32 and absf(front.x)>8 and absf(n.x)>0.95:
		terrace(front,n)
	var p:=front+n*0.065+Vector3.UP*0.052
	# Planters flanking the display. Keep the centre clear for entrances.
	for side in [-1,1]:
		var pot:Vector3=p+x*side*1.12+n*0.14
		c.ledge(pot,x,n,0.22,0.32,0.32,Color("99543b"))
		c.ledge(pot+Vector3.UP*0.29,x,n,0.25,0.35,0.07,Color("cf835b"))
		for j in 3:
			var sprig:Vector3=pot+x*(j-1)*0.14+Vector3.UP*0.36+n*0.05
			var h:=0.19 if j==1 else 0.11
			c.ledge(sprig,x,n,0.082,0.22,h,Color("416436"))
			c.ledge(sprig+Vector3.UP*h+n*0.08,x,n,0.052,0.11,0.075,Color("e95041") if i%2 else Color("ffc251"))
	var corners:=[p-x*1.35,p+x*1.35,p+x*1.35+Vector3.UP*1.956,p-x*1.35+Vector3.UP*1.956]
	var uv:=[Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]
	for k in [0,1,2,0,2,3]:
		windows.set_normal(n)
		windows.set_uv(Vector2(i%2,i/2)*0.5+Vector2.ONE*0.004+uv[k]*0.492)
		windows.add_vertex(corners[k])
	for sign_side in [-1,1]:
		var edge:Vector3=p+sign_side*x*1.366
		c.ledge(edge,x,n,0.051,0.058,1.96,Color("3b342d"))
		c.ledge(edge,x,n,0.074,0.076,0.32,Color("baaa8c"))
	c.ledge(p,x,n,1.39,0.126,0.074,Color("b49776"))

func finish()->void:
	if displays:
		var fronts:=MeshInstance3D.new()
		fronts.mesh=windows.commit()
		fronts.material_override=glass
		fronts.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fronts)
	for z in range(-32,42,16):
		for side in [-1,1]:lamp(Vector3(centre(z)+side*4.08,0,z),side)
	for z in range(64,END,18):
		for side in [-1,1]:lamp(Vector3(centre(z)+side*2.9,0,z),side)
	# Keep crossings clear. The thin edging is part of the ground, without collision shapes.
	c.windows=SurfaceTool.new()
	c.windows.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in c.data.roads:
		if r[3] not in ["El Passeig","Passeig"]:continue
		var a:Vector3=c.point(r[0])
		var b:Vector3=c.point(r[1])
		if not inside(a.lerp(b,0.5)) or a.distance_to(b)<15:continue
		var axis:=a.direction_to(b)
		var right:=axis.cross(Vector3.UP)
		for side in [-1,1]:
			for j in range(3,int(a.distance_to(b))-2):
				var mid:=a+axis*(j+0.5)
				if mid.z>END or mid.z<START:continue
				var curb:Vector3=mid+right*side*(r[2]*0.5+0.084)+Vector3.UP*0.028
				c.ledge(curb,axis,right,0.492,0.092,0.073,Color("ab9f8d").darkened((j%5)*0.024))
				if j%14==5:
					for k in 8:
						var bar:Vector3=curb+right*side*(-0.235)+axis*(k-4)*0.046
						bar.y=0.047
						c.ledge(bar,axis,right,0.017,0.121,0.009,Color("393836"))
	# Low segmented speed cushions, sampled by the wheel springs.
	for z in [-22.0,16.0]:
		for i in range(-5,6):
			var at:=Vector3(centre(z+i*0.15),0.05,z+i*0.15)
			var height:=preload("res://road_feedback.gd").bump(at)
			for j in 9:
				var tint:=Color("e9cf87") if j%2==0 and abs(i)>1 else Color("343637")
				c.ledge(at+Vector3.RIGHT*(j-4)*0.7,Vector3.RIGHT,Vector3.BACK,0.349,0.15,height,tint)
	c.finish(c.windows,false)
	setup_halos()
	setup_rain()

func lamp(p:Vector3,side:int)->void:
	var base:=Node3D.new()
	add_child(base)
	base.position=p
	lamp_bases.append(base)
	lanterns.append(p+Vector3.UP*4.05)
	var iron:=Color("283d3a")
	var bronze:=Color("ae8043")
	for piece in [[0.185,0.205,0.14,0.07],[0.094,0.15,0.59,0.425],[0.124,0.127,0.055,0.75],[0.048,0.08,3.0,2.18],[0.14,0.056,0.18,3.71],[0.185,0.132,0.06,3.82],[0.032,0.312,0.172,4.36],[0.034,0.055,0.11,4.50]]:
		c.cylinder(base,piece[0],piece[1],piece[2],Vector3.UP*piece[3],iron,8)
	for y in [0.19,0.67,3.57,3.82,4.27]:
		var radius:=0.207 if y>3.7 else (0.157 if y<0.6 else 0.097)
		c.cylinder(base,radius,radius,0.038,Vector3.UP*y,bronze,8)
	for j in 6:
		var post:=Vector3(cos(j*PI/3),0,sin(j*PI/3))*0.187
		c.cylinder(base,0.014,0.014,0.444,post+Vector3.UP*4.05,iron,5)
	# Hanging geraniums face away from the lane, above head height.
	if int(p.z) not in POSTS and int(p.z)%4==0:
		var arm:=Vector3(side*0.34,2.95,0)
		c.box(base,Vector3(0.74,0.042,0.05),arm,iron)
		var hook:=Vector3(side*0.63,2.95,0)
		c.cylinder(base,0.014,0.014,0.22,hook-Vector3.UP*0.11,bronze,5)
		var bowl:=hook-Vector3.UP*0.35
		c.cylinder(base,0.25,0.125,0.22,bowl,Color("974c34"),8)
		for j in 6:
			var fringe:=Vector3(cos(j*PI/3),0,sin(j*PI/3))*0.21
			c.cylinder(base,0.12,0.07,0.18,bowl+fringe+Vector3.UP*0.10,Color("385734"),5)
			c.cylinder(base,0.061,0.046,0.078,bowl+fringe*1.25+Vector3.UP*0.19,Color("cf4051"),5)
	if side==1 and int(p.z) in POSTS:
		c.box(base,Vector3(0.13,0.88,0.62),Vector3(-0.1,1.66,0),bronze)
		c.box(base,Vector3(0.14,0.81,0.55),Vector3(-0.11,1.66,0),iron)
		var plaque:=Label3D.new()
		plaque.text="RÀDIO\n404\n• %02d •"%(POSTS.find(int(p.z))+1)
		plaque.position=Vector3(-0.19,1.66,0)
		plaque.rotation.y=-PI/2
		plaque.pixel_size=0.003
		plaque.font_size=42
		plaque.modulate=Color("ffdf96")
		plaque.visibility_range_end=38
		plaque.outline_modulate=Color("182a2d")
		base.add_child(plaque)
	c.bake_parts(base,145)
	var diffuser:MeshInstance3D=c.cylinder(base,0.181,0.154,0.415,Vector3.UP*4.05,Color.WHITE,6)
	diffuser.material_override=bulbs
	diffuser.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	diffuser.visibility_range_end=145
	var glow:=OmniLight3D.new()
	base.add_child(glow)
	glow.position=Vector3(-side*0.28,3.86,0)
	glow.omni_attenuation=1.38
	glow.distance_fade_enabled=true
	glow.distance_fade_begin=34
	glow.distance_fade_length=16
	c.lamps.append(glow)

func setup_halos()->void:
	# One instanced draw, depth tested against buildings. No extra light sources.
	var ramp:=Gradient.new()
	ramp.offsets=PackedFloat32Array([0.0,0.21,0.55,1.0])
	ramp.colors=PackedColorArray([Color(1,1,1,0.75),Color(1,1,1,0.32),Color(1,1,1,0.08),Color(1,1,1,0)])
	var texture:=GradientTexture2D.new()
	texture.gradient=ramp
	texture.fill=GradientTexture2D.FILL_RADIAL
	texture.fill_from=Vector2(0.5,0.5)
	texture.fill_to=Vector2(1,0.5)
	halo_material.albedo_texture=texture
	halo_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_material.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	halo_material.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	var quad:=QuadMesh.new()
	quad.size=Vector2(2.4,2.4)
	quad.material=halo_material
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=quad
	batch.instance_count=lanterns.size()
	for i in lanterns.size():
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,lanterns[i]))
	halos.multimesh=batch
	halos.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halos.extra_cull_margin=2
	halos.hide()
	add_child(halos)

func setup_rain()->void:
	rain=MultiMeshInstance3D.new()
	add_child(rain)
	var drops:=MultiMesh.new()
	drops.transform_format=MultiMesh.TRANSFORM_3D
	var streak:=QuadMesh.new()
	streak.size=Vector2(0.012,0.28)
	drops.mesh=streak
	drops.instance_count=1500
	var rng:=RandomNumberGenerator.new()
	rng.seed=4013
	for i in drops.instance_count:
		drops.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(rng.randf_range(-10,10),rng.randf_range(-6,6),rng.randf_range(-10,10))))
	rain.multimesh=drops
	rain.custom_aabb=AABB(Vector3(-12,-7,-12),Vector3(24,14,24))
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://rain.gdshader")
	rain.material_override=mat
	rain.hide()

func light(dark:float)->void:
	if absf(last_light-dark)<0.008:return
	last_light=dark
	glass.emission_energy_multiplier=0.075+0.60*dark
	bulbs.emission_energy_multiplier=0.08+3.8*dark
	for label in signs:label.shaded=dark<0.42

func halo_visible(at:Vector3,indoors:bool)->bool:
	return level>0 and last_light>0.08 and not indoors and absf(at.x)<105 and at.z>START-105 and at.z<END+105

func tint_halos(wet:float)->void:
	halo_material.albedo_color=Color(1.0,0.64,0.31,last_light*(0.62+wet*0.33))

func view(camera:Camera3D,wet:float,indoors:bool)->void:
	halos.visible=halo_visible(camera.position,indoors)
	if halos.visible:tint_halos(wet)
	rain.visible=not indoors and wet>0.04 and level>0
	if rain.visible:
		rain.position=camera.global_position
		rain.multimesh.visible_instance_count=int([0,440,990,1500][level]*wet)

# Only the three broad forecourts at the north end have room for seating.
var cafes:Array[Node3D]=[]
var menus:Array[Label3D]=[]
var service:=-1
var menu_ca:=false
const MENU_ES:=["CERRADO","DESAYUNOS","MENÚ DEL DÍA","MERIENDA","TAPAS"]
const MENU_CA:=["TANCAT","ESMORZARS","MENÚ DEL DIA","BERENAR","TAPES"]

func terrace(front:Vector3,n:Vector3)->void:
	var patio:=Node3D.new()
	add_child(patio)
	patio.position=front+n*1.45
	patio.rotation.y=atan2(n.x,n.z)
	cafes.append(patio)
	var metal:=Color("234342")
	var wood:=Color("b66a3f")
	var linen:=Color("f7e6be")
	for side in [-1,1]:
		var origin:=Vector3(side*1.17,0.03,0)
		c.cylinder(patio,0.21,0.24,0.055,origin,metal)
		c.cylinder(patio,0.036,0.048,0.68,origin+Vector3.UP*0.35,metal)
		c.cylinder(patio,0.37,0.37,0.065,origin+Vector3.UP*0.71,wood,16)
		for seat in [-1,1]:
			var p:Vector3=origin+Vector3.RIGHT*seat*0.61
			for dx in [-0.15,0.15]:
				for dz in [-0.14,0.14]:
					c.box(patio,Vector3(0.035,0.43,0.035),p+Vector3(dx,0.215,dz),metal)
			c.box(patio,Vector3(0.39,0.05,0.38),p+Vector3.UP*0.44,wood)
			c.box(patio,Vector3(0.04,0.38,0.36),p+Vector3(seat*0.18,0.63,0),metal)
			c.cylinder(patio,0.084,0.084,0.014,origin+Vector3(seat*0.21,0.75,0),linen)
			c.cylinder(patio,0.051,0.032,0.073,origin+Vector3(seat*0.21,0.79,0),linen)
			c.cylinder(patio,0.042,0.042,0.004,origin+Vector3(seat*0.21,0.828,0),Color("512619"))
	c.bake_parts(patio,62)
	var sign:=Label3D.new()
	add_child(sign)
	sign.position=front+n*0.18+Vector3.UP*1.46
	sign.rotation.y=patio.rotation.y
	sign.font_size=42
	sign.pixel_size=0.0035
	sign.modulate=Color("ffe1a0")
	sign.outline_size=10
	sign.visibility_range_end=28
	menus.append(sign)

func trading(hour:float,ca:bool)->void:
	var slot:=0
	if hour>=8 and hour<22:
		slot=1 if hour<13 else (2 if hour<16 else (3 if hour<19 else 4))
	if slot==service and ca==menu_ca:return
	service=slot
	menu_ca=ca
	for i in cafes.size():
		cafes[i].visible=slot!=0
		menus[i].text=(MENU_CA if ca else MENU_ES)[slot]

func nearest_cafe(at:Vector3,radius:float)->int:
	var best:=radius*radius
	var index:=-1
	for i in cafes.size():
		var d:=at.distance_squared_to(cafes[i].position)
		if d<best:
			index=i
			best=d
	return index
