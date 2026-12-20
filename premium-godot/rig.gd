extends Skeleton3D
# Rigid bone attachments keep the rig portable to WebGL without a separate skin texture.
var game:Node3D
var bones:Dictionary={}
var phase:=0.0
var breath:=0.0
var blink:Node3D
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
	var skin:=Color("c88461")
	var charcoal:=Color("211d21")
	var sole:=Color("e5d7bd")
	var hips:=joint("Pelvis","",Vector3.UP*0.93)
	shape(hips,Vector3.ZERO,Vector3(0.198,0.135,0.13),jeans)
	var spine:=joint("Spine","Pelvis",Vector3.UP*0.08)
	game.jacket=cloth(spine,Vector3.UP*0.218,0.242,0.19,0.49,coat,0.63)
	shape(spine,Vector3.UP*0.427,Vector3(0.243,0.09,0.14),coat).material_override=game.jacket.material_override
	cloth(spine,Vector3.ZERO,0.2,0.202,0.055,charcoal,0.66)
	game.city.box(spine,Vector3(0.012,0.43,0.029),Vector3(0,0.234,-0.139),sole)
	cloth(spine,Vector3.UP*0.51,0.078,0.101,0.16,skin)
	cloth(spine,Vector3.UP*0.475,0.14,0.17,0.077,Color("d59844"))
	shape(spine,Vector3(0,0.236,0.173),Vector3(0.185,0.227,0.113),leather)
	shape(spine,Vector3(0,0.15,0.248),Vector3(0.143,0.105,0.054),Color("713a2a"))
	game.city.box(spine,Vector3(0.07,0.046,0.014),Vector3(0,0.326,0.278),Color("d3b479"))
	var head:=joint("Head","Spine",Vector3.UP*0.565)
	shape(head,Vector3(0,0.106,-0.01),Vector3(0.122,0.166,0.139),skin)
	shape(head,Vector3(0,0.174,0.019),Vector3(0.133,0.129,0.143),charcoal)
	shape(head,Vector3(0,0.068,-0.147),Vector3(0.019,0.031,0.021),skin)
	shape(head,Vector3(0,0.019,-0.129),Vector3(0.037,0.007,0.007),Color("773c32"))
	blink=Node3D.new()
	head.add_child(blink)
	blink.position.y=0.105
	for s in [-1,1]:
		var suffix:="L" if s<0 else "R"
		shape(head,Vector3(0.117*s,0.087,0),Vector3(0.022,0.034,0.021),skin)
		shape(blink,Vector3(0.049*s,0,-0.14),Vector3(0.022,0.01,0.009),charcoal)
		shape(head,Vector3(0.048*s,0.13,-0.135),Vector3(0.037,0.008,0.008),charcoal)
		game.city.box(spine,Vector3(0.036,0.41,0.032),Vector3(0.135*s,0.27,-0.12),Color("633829")).rotation.z=-s*0.14
		var thigh:=joint("Hip"+suffix,"Pelvis",Vector3(s*0.105,0,0))
		cloth(thigh,Vector3.DOWN*0.206,0.104,0.081,0.424,jeans,1.08)
		var shin:=joint("Knee"+suffix,"Hip"+suffix,Vector3.DOWN*0.413)
		shape(shin,Vector3.ZERO,Vector3(0.081,0.092,0.087),jeans)
		cloth(shin,Vector3.DOWN*0.205,0.083,0.058,0.415,jeans)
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
		shape(hand,Vector3.DOWN*0.034,Vector3(0.045,0.077,0.056),skin)
func animate(dt:float,movement:float,speed:float)->void:
	breath+=dt
	blend=move_toward(blend,movement,dt*7)
	crouch=move_toward(crouch,float(game.campaign.cover),dt*6)
	stride=move_toward(stride,clampf((speed-3.4)/2.6,0,1),dt*4)
	phase+=dt*lerpf(9.4,14.4,stride)*blend
	var air:bool=not game.character.is_on_floor()
	if was_air and not air:landing=1.0
	was_air=air
	landing=move_toward(landing,0,dt*4.6)
	recoil=move_toward(recoil,1.0 if game.campaign.reload_time>0 else 0.0,dt*9.0)
	var swing:=sin(phase)*blend
	blink.scale.y=0.05 if fmod(breath,3.8)<0.12 else 1.0
	set_bone_pose_position(0,Vector3(0,0.93-0.085*landing-0.18*crouch+absf(swing)*0.041+0.006*sin(3*breath),0))
	roll("Spine",-0.17*landing-0.12*blend-0.24*crouch,-0.108*swing,0.033*swing)
	roll("Head",0.08*blend+0.18*crouch,0.11*sin(breath)*(1-blend)+0.09*swing)
	for s in [-1,1]:
		var id:="L" if s<0 else "R"
		var hip:float=s*swing*(0.43+0.26*stride)+crouch*0.69+landing*0.26
		var knee:=-maxf(0,cos(phase)*s)*blend*(0.72+0.53*stride)-1.34*crouch-landing*0.52
		if air:
			hip=0.54 if s<0 else -0.29
			knee=-0.68
		roll("Hip"+id,hip)
		roll("Knee"+id,knee)
		roll("Foot"+id,-hip-knee*0.75)
		roll("Shoulder"+id,lerpf(-s*swing*0.52-0.16,1.2,recoil),0,s*(0.45 if air else 0.114))
		roll("Elbow"+id,lerpf(0.36+stride*blend*0.73,0.21,recoil))
