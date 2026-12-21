extends RefCounted
const INK:=["1b665f","743842","264365","974a26","2f5747"]
static func build(g:Node3D)->int:
	var sites:Array=g.venues.SITES
	var choices:Dictionary={}
	for b in g.city.data.buildings:
		var p:Array=b.p
		var first:Vector3=g.city.point(p[0])
		for i in sites.size():
			if first.distance_squared_to(sites[i])>4900:continue
			for j in p.size():
				var a:Vector3=g.city.point(p[j-1])
				var d:Vector3=g.city.point(p[j])-a
				if d.length()<4.4:continue
				var x:=d.normalized()
				var center:Vector3=a+x*clampf(x.dot(sites[i]-a),2.15,d.length()-2.15)
				var n:=x.cross(Vector3.UP)
				if n.dot(sites[i]-center)<0:n=-n
				var score:=center.distance_to(sites[i])
				if score<choices.get(i,[32])[0]:choices[i]=[score,center,n]
	var placed:Array[Vector3]=g.city.decorated.duplicate()
	var existing:=placed.size()
	for i in choices:
		var center:Vector3=choices[i][1]
		var skip:=false
		for prev in placed:
			if prev.distance_to(center)<4.25:skip=true
		if skip:continue
		placed.append(center)
		var n:Vector3=choices[i][2]
		var shop:=Node3D.new()
		g.city.add_child(shop)
		shop.transform=Transform3D(Basis(Vector3.UP.cross(n),Vector3.UP,n),center+n*0.18)
		var paint:=Color(INK[i%5])
		var ivory:=Color("f7dfb3")
		g.city.box(shop,Vector3(4,2.85,0.12),Vector3(0,1.45,0),paint)
		for j in [-1,0,1]:
			g.city.box(shop,Vector3(1.13,1.94,0.05),Vector3(j*1.28,1.05,0.08),Color("203340"))
			g.city.box(shop,Vector3(1.12,0.05,0.07),Vector3(j*1.28,1.54,0.13),ivory)
			if j!=0:
				for k in 5:
					var height:float=0.22+0.055*((i+k)%5)
					g.city.box(shop,Vector3(0.16,height,0.09),Vector3(j*1.28-0.42+k*0.21,0.41+height/2,0.16),Color(INK[(k+i)%5]).lightened(0.36))
		for k in 15:
			g.city.box(shop,Vector3(0.27,0.08,0.82),Vector3((k-7)*0.27,2.19,0.42),ivory if k%2 else paint).rotation.x=0.23
		g.city.bake_parts(shop,85)
		var title:=Label3D.new()
		shop.add_child(title)
		title.position=Vector3(0,2.59,0.1)
		title.text=g.venues.NAMES[i].to_upper()
		title.pixel_size=0.007
		title.font_size=mini(48,int(790.0/title.text.length()))
		title.modulate=ivory
		title.visibility_range_end=55
	return placed.size()-existing
