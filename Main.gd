extends Node3D
var player: Node3D
var npc: Node3D
var camera: Camera3D
var held = Vector2.ZERO
var status: Label
func block(parent: Node3D, pos: Vector3, size: Vector3, color: Color):
	var m = MeshInstance3D.new()
	var b = BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	return m
func character(pos: Vector3, color: Color, cat: bool):
	var p = Node3D.new()
	add_child(p)
	p.position = pos
	block(p, Vector3(0,0.8,0), Vector3(0.5,0.65,0.35), color)
	block(p, Vector3(0,1.35,0), Vector3(0.5,0.45,0.45), Color.BISQUE)
	for x in [-0.15,0.15]:
		block(p, Vector3(x,0.25,0), Vector3(0.19,0.5,0.22), Color.DARK_SLATE_BLUE)
		if cat:
			var ear = block(p, Vector3(x,1.65,0), Vector3(0.18,0.25,0.16), color)
			ear.rotation.z = x
	if cat:
		block(p, Vector3(0,0.6,0.45), Vector3(0.13,0.13,0.65), color)
	return p
func _ready():
	var light = DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-55,-35,0)
	light.shadow_enabled = true
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.SKY_BLUE
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	add_child(env)
	block(self, Vector3(0,-0.15,0), Vector3(40,0.3,40), Color.SEA_GREEN)
	block(self, Vector3(0,0.02,-6), Vector3(8,0.1,7), Color.WHEAT)
	block(self, Vector3(0,1.5,-9.5), Vector3(8,3,0.2), Color.BURLYWOOD)
	for x in [-4,4]:
		block(self, Vector3(x,1.5,-6), Vector3(0.2,3,7), Color.BURLYWOOD)
	block(self, Vector3(2,0.3,-7), Vector3(2,0.6,1), Color.CORNFLOWER_BLUE)
	player = character(Vector3.ZERO, Color.MEDIUM_PURPLE,true)
	npc = character(Vector3(2,0,-3), Color.TEAL,false)
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	var ui = CanvasLayer.new()
	add_child(ui)
	status = Label.new()
	status.text = "CatBoy Life 0.1.0"
	status.position = Vector2(20,15)
	ui.add_child(status)
	for i in range(4):
		var btn = Button.new()
		btn.text = ["↑","←","↓","→"][i]
		btn.position = [Vector2(90,340),Vector2(20,410),Vector2(90,410),Vector2(160,410)][i]
		btn.size = Vector2(65,65)
		ui.add_child(btn)
		var d = [Vector2(0,-1),Vector2(-1,0),Vector2(0,1),Vector2(1,0)][i]
		btn.button_down.connect(func(): held = d)
		btn.button_up.connect(func(): held = Vector2.ZERO)
	var talk = Button.new()
	talk.text = "Talk"
	talk.position = Vector2(800,410)
	talk.size = Vector2(130,65)
	ui.add_child(talk)
	talk.pressed.connect(func(): status.text = "Hello! Let's explore." if player.position.distance_to(npc.position)<3 else "Move closer to your companion.")
func _process(delta):
	var d = held + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var v = Vector3(d.x,0,d.y)
	if v.length()>0.01:
		player.position += v.normalized()*3*delta
		player.position.x = clampf(player.position.x,-19,19)
		player.position.z = clampf(player.position.z,-19,19)
		player.rotation.y = atan2(v.x,v.z)
	camera.position = player.position + Vector3(5,6,8)
	camera.look_at(player.position+Vector3.UP)
