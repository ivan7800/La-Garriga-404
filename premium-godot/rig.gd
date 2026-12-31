extends Skeleton3D
# Hybrid rig with a skinned jacket and rigid accessories.
var game:Node3D
var bones:Dictionary={}
var phase:=0.0
var breath:=0.0
var portrait=preload('res://portrait.gd').new()
var blend:=0.0
var crouch:=0.0
var stride:=0.0
var recoil:=0.0
var landing:=0.0
var was_air:=false
func joint(id:String,parent_id:String,offset:Vector3)->BoneAttachment3D:
	var i:=get_bone_count()
	add_bone(id)
	bones[id]=i
	if parent_id!="":set_bone_parent(i,bones[parent_id])
	set_bone_rest(i,Transform3D(Basis.IDENTITY,offset))
	reset_bone_pose(i)
	var link:=BoneAttachment3D.new()
	add_child(link)
	link.bone_idx=i
	return link
func roll(id:String,x:float,y:=0.0,z:=0.0)->void:
	set_bone_pose_rotation(bones[id],Quaternion.from_euler(Vector3(x,y,z)))
func shape(parent:Node3D,p:Vector3,r:Vector3,tint:Color)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	var ball:=SphereMesh.new()
	ball.radial_segments=16
	ball.rings=9
	m.mesh=ball
	m.scale=Vector3(2*r.x,r.y,2*r.z)
	m.position=p
	parent.add_child(m)
	m.material_override=game.city.material(tint)
	return m
func cloth(parent:Node3D,pos:Vector3,top:float,low:float,h:float,col:Color,depth:=1.0)->MeshInstance3D:
	var m:MeshInstance3D=game.city.cylinder(parent,top,low,h,pos,col,16)
	m.scale.z=depth
	return m
func setup(owner_game:Node3D)->void:
	game=owner_game
	var jeans:=Color("263544")
	var coat:=Color("384f54")
	var leather:=Color("944727")
	var skin:=preload("res://portrait.gd").complexion(9)
	var charcoal:=Color("211d21")
	var sole:=Color("e5d7bd")
	var hips:=joint("Pelvis","",Vector3.UP*0.93)
	shape(hips,Vector3.ZERO,Vector3(0.198,0.135,0.13),jeans)
	var spine:=joint("Spine","Pelvis",Vector3.UP*0.08)
	game.jacket=tailor(coat)
	cloth(spine,Vector3.ZERO,0.2,0.202,0.055,charcoal,0.66)
	game.city.box(spine,Vector3(0.012,0.43,0.029),Vector3(0,0.234,-0.139),sole)
	cloth(spine,Vector3.UP*0.51,0.078,0.101,0.16,skin)
	cloth(spine,Vector3.UP*0.475,0.14,0.17,0.077,Color("d59844"))
	shape(spine,Vector3(0,0.236,0.173),Vector3(0.185,0.227,0.113),leather)
	shape(spine,Vector3(0,0.15,0.248),Vector3(0.143,0.105,0.054),Color("713a2a"))
	game.city.box(spine,Vector3(0.07,0.046,0.014),Vector3(0,0.326,0.278),Color("d3b479"))
	var head:=joint("Head","Spine",Vector3.UP*0.565)
	head.add_child(portrait)
	portrait.position.y=0.104
	portrait.design(game.city,9)
	for s in [-1,1]:
		var suffix:="L" if s<0 else "R"
		game.city.box(spine,Vector3(0.036,0.41,0.032),Vector3(0.135*s,0.27,-0.12),Color("633829")).rotation.z=-s*0.14
		var thigh:=joint("Hip"+suffix,"Pelvis",Vector3(s*0.105,0,0))
		cloth(thigh,Vector3.DOWN*0.206,0.104,0.081,0.424,jeans,1.08)
		var shin:=joint("Knee"+suffix,"Hip"+suffix,Vector3.DOWN*0.413)
		shape(shin,Vector3.ZERO,Vector3(0.081,0.092,0.087),jeans)
		cloth(shin,Vector3.DOWN*0.096,0.077,0.084,0.2,jeans,1.09)
		cloth(shin,Vector3.DOWN*0.294,0.084,0.054,0.208,jeans,1.09)
		cloth(shin,Vector3.DOWN*0.394,0.061,0.061,0.042,jeans.lightened(0.13))
		var foot:=joint("Foot"+suffix,"Knee"+suffix,Vector3.DOWN*0.41)
		shape(foot,Vector3(0,-0.023,-0.047),Vector3(0.083,0.074,0.161),charcoal)
		shape(foot,Vector3(0,-0.076,-0.049),Vector3(0.085,0.024,0.163),sole)
		var arm:=joint("Shoulder"+suffix,"Spine",Vector3(s*0.239,0.406,0))
		shape(arm,Vector3.ZERO,Vector3(0.085,0.092,0.094),coat).material_override=game.jacket.material_override
		cloth(arm,Vector3.DOWN*0.146,0.086,0.064,0.295,coat).material_override=game.jacket.material_override
		var forearm:=joint("Elbow"+suffix,"Shoulder"+suffix,Vector3.DOWN*0.291)
		cloth(forearm,Vector3.DOWN*0.095,0.069,0.05,0.237,coat).material_override=game.jacket.material_override
		cloth(forearm,Vector3.DOWN*0.21,0.053,0.05,0.038,charcoal)
		var hand:=joint("Wrist"+suffix,"Elbow"+suffix,Vector3.DOWN*0.24)
		shape(hand,Vector3.DOWN*0.034,Vector3(0.034,0.075,0.05),skin)
		shape(hand,Vector3(-s*0.023,-0.047,-0.046),Vector3(0.019,0.043,0.018),skin).rotation.x=0.38
		game.city.box(spine,Vector3(0.025,0.285,0.019),Vector3(0.097*s,0.255,0.266),Color("462f26"))
		game.city.box(spine,Vector3(0.041,0.038,0.022),Vector3(0.097*s,0.199,0.282),Color("b19a65"))
	game.jacket.skin=create_skin_from_rest_transforms()

func animate(dt:float,movement:float,speed:float)->void:
	breath+=dt
	blend=move_toward(blend,movement,dt*7)
	crouch=move_toward(crouch,float(game.campaign.cover),dt*6)
	stride=move_toward(stride,clampf((speed-3.4)/2.6,0,1),dt*4)
	# Advance the stance by the ground distance, including partial stick input.
	if game.character.is_on_floor():phase=fmod(phase+dt*movement*speed*lerpf(2.76,2.4,stride),TAU)
	var air:bool=not game.character.is_on_floor()
	if was_air and not air:landing=1.0
	was_air=air
	landing=move_toward(landing,0,dt*4.6)
	var attack:float=game.campaign.reload_time
	recoil=move_toward(recoil,smoothstep(0.0,0.22,attack),dt*14.0)
	var twist:float=0 if game.campaign.last_shot else game.campaign.punch_side*recoil
	var swing:=sin(phase)*blend
	var settle:=sin(2.1*breath)*(1.0-blend)
	portrait.animate(breath,false)
	set_bone_pose_position(0,Vector3(0.018*cos(phase)*blend+0.006*settle,0.93-0.085*landing-0.18*crouch+swing*swing*0.035+0.006*sin(3*breath),0))
	roll("Pelvis",0,0.094*swing,-0.038*swing)
	roll("Spine",-0.17*landing-0.12*blend-0.24*crouch,-0.15*swing+0.32*twist,0.033*swing+0.012*settle)
	var glance:=maxf(0.0,sin(breath*0.81)-0.58)*(1-blend)*(1-recoil)
	roll("Head",0.08*blend+0.18*crouch+glance*0.13,glance*0.82*sin(breath*1.6)+0.11*sin(breath)*(1-blend)+0.07*swing-0.035*settle)
	for s in [-1,1]:
		var id:="L" if s<0 else "R"
		var hip:float=s*swing*(0.43+0.26*stride)+crouch*0.69+landing*0.26
		var knee:=-maxf(0,cos(phase)*s)*blend*(0.72+0.53*stride)-1.34*crouch-landing*0.52
		if air:
			hip=0.54 if s<0 else -0.29
			knee=-0.68
		roll("Hip"+id,hip)
		roll("Knee"+id,knee)
		roll("Foot"+id,-hip-knee*0.75+0.158*blend*maxf(0,-s*cos(phase)))
		roll("Wrist"+id,0.063*sin(phase+0.22)*s*blend,0,s*0.067)
		var striking:bool=game.campaign.last_shot or game.campaign.punch_side==s
		var extension:float=recoil if striking else recoil*0.43
		roll("Shoulder"+id,lerpf(-s*sin(phase-0.19)*blend*0.52-0.16,1.36,extension),0,s*(0.45 if air else 0.114))
		roll("Elbow"+id,lerpf(0.36+stride*blend*0.73-s*swing*0.15,0.21 if striking else 1.32,recoil))

# Elliptical sections in skeleton rest space with four weight slots per vertex.
func tailor(tint:Color)->MeshInstance3D:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cuts:=[[0.975,0.198,0.132],[1.025,0.204,0.136],[1.052,0.21,0.14],
		[1.12,0.201,0.131],[1.27,0.223,0.148],[1.404,0.246,0.143],
		[1.463,0.224,0.126],[1.494,0.126,0.11],[1.528,0.108,0.089]]
	for row in cuts.size():
		var cut:Array=cuts[row]
		var f:=smoothstep(0.98,1.3,cut[0])
		for i in 32:
			var a:=TAU*i/32
			var fold:=1.0+0.021*sin(a*7+cut[0]*9)
			surface.set_bones(PackedInt32Array([bones.Pelvis,bones.Spine,0,0]))
			surface.set_weights(PackedFloat32Array([1-f,f,0,0]))
			surface.set_uv(Vector2(i/32.0,row/8.0))
			surface.add_vertex(Vector3(cos(a)*cut[1]*fold,cut[0],sin(a)*cut[2]*fold))
			if row>0:
				var p:=(row-1)*32+i
				var q:=(row-1)*32+(i+1)%32
				for idx in [p,q,q+32,p,q+32,p+32]:surface.add_index(idx)
	surface.generate_normals()
	var jacket:=MeshInstance3D.new()
	jacket.mesh=surface.commit()
	jacket.material_override=game.city.material(tint)
	jacket.material_override.roughness=0.93
	jacket.name="Tramuntana"
	add_child(jacket)
	jacket.skeleton=NodePath("..")
	return jacket
