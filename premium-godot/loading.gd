extends CanvasLayer
var status:=Label.new()
var bar:=ColorRect.new()
func _ready():
	layer=50
	var background:=ColorRect.new()
	background.color=Color("0a1a21")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title:=Label.new()
	title.text="LA GARRIGA   /   404"
	title.position=Vector2(94,273)
	title.add_theme_font_size_override("font_size",46)
	title.modulate=Color("edbf71")
	add_child(title)
	status.position=Vector2(96,358)
	status.add_theme_font_size_override("font_size",22)
	add_child(status)
	var rail:=ColorRect.new()
	rail.position=Vector2(96,424)
	rail.size=Vector2(1088,5)
	rail.color=Color("23414a")
	add_child(rail)
	bar.color=Color("78e6c6")
	rail.add_child(bar)
func stage(completed:int,description:String):
	status.text="%s   ·   %d / 4"%( [description,completed+1] )
	bar.size=Vector2(1088*completed/4,5)
	await RenderingServer.frame_post_draw
