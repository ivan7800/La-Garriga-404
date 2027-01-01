extends RefCounted
## Four terrain samples under the wheel footprint for visual pitch and roll.
## The active vehicle's collision support remains a separate physical capsule;
## this is a geometric chassis pose, not a rigid-body suspension simulation.
static func sample(terrain:Control,base:Transform3D,wheelbase:float,track:float)->Vector2:
	var front:Vector3=-base.basis.z*wheelbase*0.5
	var side:Vector3=base.basis.x*track*0.5
	var p:=base.origin
	var fl:Vector3=p+front-side
	var fr:Vector3=p+front+side
	var rl:Vector3=p-front-side
	var rr:Vector3=p-front+side
	var hfl:float=terrain.point(fl.x,fl.z).y
	var hfr:float=terrain.point(fr.x,fr.z).y
	var hrl:float=terrain.point(rl.x,rl.z).y
	var hrr:float=terrain.point(rr.x,rr.z).y
	var pitch:=atan2((hfl+hfr-hrl-hrr)*0.5,maxf(1.0,wheelbase))
	var roll:=atan2((hfr+hrr-hfl-hrl)*0.5,maxf(0.7,track))
	return Vector2(clampf(pitch,-0.5,0.5),clampf(roll,-0.42,0.42))
