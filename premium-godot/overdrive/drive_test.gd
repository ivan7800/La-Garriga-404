extends SceneTree
## Isolated physics fixtures. Run with --headless --fixed-fps 60 --script res://overdrive/drive_test.gd
const Drive = preload("res://overdrive/drive.gd")
const DT := 1.0 / 60.0
var car := Drive.new()
var checks := 0
var failures := 0
var rewards: Array[StringName] = []
var hits: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS: " if ok else "FAIL: ", label)

func ticks(n: int, throttle: float, steer := 0.0, brake := false, boost := false, wet := 0.0) -> float:
	var distance := 0.0
	for i in n:
		car.step(DT, throttle, steer, brake, boost, wet)
		distance += car.speed * DT
	return distance

func run() -> void:
	car.reward.connect(func(kind, _id, _points): rewards.append(kind))
	car.collision.connect(func(zone, _force): hits.append(zone))
	ticks(60, 0, 1)
	check(car.yaw == 0.0 and car.velocity == Vector3.ZERO, "stationary steering")
	car.reset()
	var distance := ticks(180, 1)
	var peak := car.speed
	check(peak > 23 and peak < 25 and car.pitch > 0 and car.rpm > 4000, "progressive acceleration and load transfer")
	var stop := ticks(180, 0, 0, true)
	check(car.speed == 0 and stop > 18 and stop < 22, "controlled braking to rest")
	print("CUSTOM_3S speed_m_s=", peak, " distance_m=", distance, " braking_m=", stop)
	await compare_vehicle()
	ticks(60, -1, 1)
	check(car.yaw > 0.0 and car.speed == -car.tuning.reverse_speed, "reverse steering")
	car.reset()
	ticks(180, 1, 0, false, false, 1)
	check(car.speed < peak and car.speed > 10, "less traction in rain")
	ticks(60, 1, 1)
	check(car.yaw < 0 and car.roll > 0, "right turn with visual roll")
	ticks(55, 1, 1, true)
	check(car.drift > 0.5 and car.nitro > 50 and rewards.has(&"drift"), "real lateral slip earns charge")
	ticks(90, 1)
	check(car.drift < 0.01 and absf(car.roll) < 0.001, "recover after handbrake release")

	car.reset()
	ticks(90, 1, 0, false, true)
	check(car.boosting and car.nitro < 50.0, "nitro consumes charge")
	ticks(1, 1)
	ticks(15, 1, 0, false, true)
	check(not car.boosting, "boost cooldown")
	ticks(120, 1, 0, false, true)
	check(not car.boosting and car.nitro == 0.0, "nitro exhaustion")
	check(car.near_miss("van") and not car.near_miss("van") and car.score == 40, "one reward per pass")
	ticks(35, 1)
	check(not car.near_miss("van"), "per-vehicle cooldown")
	for i in 12:
		ticks(35, 1)
		car.near_miss(str(i))
	check(car.nitro == 100.0, "nitro cap")
	ticks(90, 1, 0, false, true)
	check(car.speed == car.tuning.top_speed + car.tuning.boost_speed, "boost speed cap")
	var prior := car.score
	check(not car.impact("wall", Vector3.BACK) and car.damage.front > 0.75 and car.score == prior, "full-speed wall cannot earn a takedown")
	check(car.velocity.is_zero_approx(), "remove velocity into wall")
	check(not car.impact("curb", Vector3.UP) and car.velocity.y == 0.0, "no vertical launch from curb")
	check(not car.impact("chaser", Vector3.FORWARD, Vector3.FORWARD * 20, true) and car.damage.back > 0, "rear-ended driver gets no points")
	car.impact("side", Vector3.LEFT, Vector3.LEFT * 7)
	car.impact("side", Vector3.LEFT, Vector3.LEFT * 9)
	car.impact("other", Vector3.RIGHT, Vector3.RIGHT * 8)
	check(hits == ["front", "back", "right", "left"], "deduplicate contacts without losing separate zones")
	car.reset()
	ticks(180, 1)
	check(not car.impact("fast", Vector3.BACK, Vector3.FORWARD * 26, true), "separating contact ignored")
	check(car.impact("rival", Vector3.BACK, Vector3.FORWARD * 5, true), "attributed rival hit")
	check(not car.impact("rival", Vector3.BACK, Vector3.ZERO, true) and car.score == 150, "no double takedown")
	car.reset(PI / 2)
	check(car.speed == 0 and car.velocity == Vector3.ZERO and car.nitro == 50 and car.score == 0 and car.damage.values().max() == 0, "reset motion, damage and points")
	ticks(90, 1)
	check(car.velocity.x < -11 and car.near_miss("van"), "reset heading and pass history")
	car.reset()
	ticks(420, 2, -2)
	check(car.speed == car.tuning.top_speed and car.steering == -1, "input saturation")
	car.reset()
	ticks(95, 1)
	car.impact("incoming", Vector3.BACK, Vector3.BACK * 40, true)
	check(car.score == 0, "faster oncoming rival cannot credit the player")
	stress()
	print("LG404_DRIVE ", checks - failures, "/", checks, " passed")
	quit(0 if failures == 0 else 1)

# Accelerated simulation only. This does not measure renderer or full-scene FPS.
func stress() -> void:
	car.reset()
	var valid := true
	for second in 1800:
		ticks(60, 1, sin(second), second % 11 == 0, second % 4 == 0, second % 2)
		car.near_miss(str(second))
		if second % 13 == 0:
			car.impact(str(second), -car.velocity.normalized())
		valid = valid and car.velocity.is_finite() and car.velocity.y == 0 and absf(car.yaw) <= PI
		valid = valid and car.nitro >= 0 and car.nitro <= 100 and car.damage.values().max() <= 1
		valid = valid and car._passes.size() <= 32 and car._contacts.size() <= 32
	check(valid, "108000 isolated physics steps with bounded events, motion and damage")

# Reference fixture, not a campaign replacement. Four powered wheels on a flat
# road at the same nominal 8 m/s² thrust and 14 m/s² braking for three seconds each.
func box(body: PhysicsBody3D, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	root.add_child(body)

func compare_vehicle() -> void:
	var road := StaticBody3D.new()
	road.position.y = -0.5
	box(road, Vector3(20, 1, 200))
	var chassis := VehicleBody3D.new()
	chassis.position.y = 1.0
	chassis.mass = 1300
	box(chassis, Vector3(1.82, 0.8, 4.3))
	for x in [-0.8, 0.8]:
		for z in [-1.385, 1.385]:
			var wheel := VehicleWheel3D.new()
			wheel.position = Vector3(x, -0.15, z)
			wheel.wheel_radius = 0.36
			wheel.wheel_rest_length = 0.25
			wheel.suspension_stiffness = 45.0
			wheel.suspension_max_force = 7500.0
			wheel.use_as_traction = true
			chassis.add_child(wheel)
	for i in 120: await physics_frame
	var start := chassis.position
	chassis.engine_force = 1300.0 * 8 / 4
	for i in 180: await physics_frame
	var end := chassis.position
	var peak := chassis.linear_velocity.length()
	chassis.engine_force = 0
	chassis.brake = 1300.0 * 14 / (4 * 60)
	for i in 180: await physics_frame
	print("VEHICLE_BODY_3S speed_m_s=", peak, " distance_m=", end.distance_to(start), " braking_m=", chassis.position.distance_to(end))
	check(peak > 5 and chassis.linear_velocity.length() < 1 and chassis.position.y > 0, "VehicleBody3D comparison moved and braked")
