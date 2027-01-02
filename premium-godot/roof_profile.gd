extends RefCounted
## Conservative stylized hip roof for near-rectangular, unprotected footprints.
## Never infer the real roof shape from a polygon. Named buildings retain their
## authored silhouettes. Eave position and footprint are unchanged.
static func plan(building:Dictionary)->Array[PackedVector3Array]:
	var result:Array[PackedVector3Array]=[]
	if not building.roof or building.name!="" or building.style!="urban" or building.p.size()!=4:
		return result
	var polygon:=PackedVector2Array()
	for v in building.p:polygon.append(Vector2(v[0],v[1]))
	if not Geometry2D.is_polygon_clockwise(polygon):polygon.reverse()
	var edges:Array[Vector2]=[]
	for i in 4:
		var e:=polygon[(i+1)%4]-polygon[i]
		if e.length()<3.0:return result
		edges.append(e)
	# Reject skewed, concave or tapered quadrilaterals: a flat cap is safer.
	for i in 4:
		if absf(edges[i].normalized().dot(edges[(i+1)%4].normalized()))>0.22:return result
		if edges[i].cross(edges[(i+1)%4])>=0.0:return result
		if absf(edges[i].length()-edges[(i+2)%4].length())>0.22*maxf(edges[i].length(),edges[(i+2)%4].length()):return result
	var a:=0 if edges[0].length()>=edges[1].length() else 1
	var p:=PackedVector3Array()
	for i in 4:
		var v:=polygon[(a+i)%4]
		p.append(Vector3(v.x,0,v.y))
	var span:float=minf(edges[(a+1)%4].length(),edges[(a+3)%4].length())
	var long_side:float=minf(edges[a].length(),edges[(a+2)%4].length())
	if span>18.0 or long_side>35.0:return result
	var rise:=clampf(span*0.17,0.65,2.1)
	var inset:=clampf(span*0.42/long_side,0.12,0.45)
	var m0:Vector3=(p[3]+p[0])*0.5
	var m1:Vector3=(p[1]+p[2])*0.5
	var r0:=m0.lerp(m1,inset)+Vector3.UP*rise
	var r1:=m0.lerp(m1,1.0-inset)+Vector3.UP*rise
	# Six triangular surfaces cover the complete original rectangle.
	for face in [[p[0],p[1],r1],[p[0],r1,r0],[p[1],p[2],r1],[p[2],p[3],r0],[p[2],r0,r1],[p[3],p[0],r0]]:
		result.append(PackedVector3Array(face))
	return result
