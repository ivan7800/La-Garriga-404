extends RefCounted
## Planar arcade controller for the isolated pilot. The host owns the collider
## and passes actual contacts back after move_and_slide(). No campaign state.
const Tuning = preload("res://overdrive/tuning.gd")

signal reward(kind: StringName, id: String, points: int)
signal collision(zone: String, force: float)

var tuning := Tuning.new()
var speed := 0.0
var yaw := 0.0
var velocity := Vector3.ZERO
var steering := 0.0
var rpm := 850.0
var drift := 0.0
var pitch := 0.0
var roll := 0.0
# Fraction of total normal load, in front-left, front-right, rear-left, rear-right order.
var wheel_load := Vector4.ONE * 0.25
var _transfer := Vector2.ZERO
var _transfer_rate := Vector2.ZERO
var nitro := 50.0
var boosting := false
var score := 0
var damage := {"front": 0.0, "back": 0.0, "left": 0.0, "right": 0.0}

var _time := 0.0
var _drift_seconds := 0.0
var _boost_ready := 0.0
var _risk_ready := 0.0
var _contacts := {}
var _passes := {}

func reset(heading := 0.0) -> void:
	speed = 0.0
	yaw = heading
	velocity = Vector3.ZERO
	steering = 0.0
	rpm = 850.0
	drift = 0.0
	pitch = 0.0
	roll = 0.0
	wheel_load = Vector4.ONE * 0.25
	_transfer = Vector2.ZERO
	_transfer_rate = Vector2.ZERO
	nitro = 50.0
	boosting = false
	score = 0
	for zone in damage:
		damage[zone] = 0.0
	_time = 0.0
	_drift_seconds = 0.0
	_boost_ready = 0.0
	_risk_ready = 0.0
	_contacts.clear()
	_passes.clear()

## Call once per physics tick. Forward is local -Z. Positive steering turns right.
func step(dt: float, throttle: float, steer: float, handbrake: bool, nitro_pressed: bool, wetness := 0.0) -> void:
	if dt <= 0.0:
		return
	_time += dt
	throttle = clampf(throttle, -1.0, 1.0)
	steer = clampf(steer, -1.0, 1.0)
	var grip := 1.0 - clampf(wetness, 0.0, 1.0) * tuning.wet_loss
	# The last suspension state limits the next tick's available force.
	var left := wheel_load.x + wheel_load.z
	var tyre_wear := lerpf(float(damage.right), float(damage.left), left)
	grip *= 1.0 - tuning.side_grip_loss * tyre_wear
	grip *= 1.0 - tuning.load_sensitivity * (wheel_load.length_squared() * 4.0 - 1.0)
	var before := speed
	_powertrain(dt, throttle, handbrake, nitro_pressed, grip)

	# Bicycle steering with decreasing wheel lock and bounded lateral acceleration.
	steering = move_toward(steering, steer, tuning.steering_rate * dt)
	var ratio := clampf(absf(speed) / tuning.top_speed, 0.0, 1.0)
	var lock_angle := tuning.steering_lock * lerpf(1.0, 0.26, ratio)
	var turn := speed * tan(lock_angle * steering) / tuning.wheelbase
	var limit := tuning.grip * grip / maxf(1.0, absf(speed))
	var sliding := handbrake and speed > 5.0
	turn = clampf(turn, -limit, limit) * (1.7 if sliding else 1.0)
	yaw = wrapf(yaw - turn * dt, -PI, PI)

	# Rotate the previous momentum into the new body frame, then recover grip.
	var lateral := velocity.dot(Vector3.RIGHT.rotated(Vector3.UP, yaw))
	var recovery := (1.4 if sliding else 10.0) * grip
	var slip := clampf(lateral * exp(-recovery * dt), -8.0, 8.0)
	velocity = Vector3(slip, 0.0, -speed).rotated(Vector3.UP, yaw)
	drift = smoothstep(2.0, 6.0, absf(slip))
	if drift > 0.25 and speed > 7.0 and absf(steering) > 0.2 and not boosting and _time >= _risk_ready:
		_drift_seconds += dt
		if _drift_seconds >= 0.4:
			_drift_seconds -= 0.4
			_award(&"drift", "", 15, 5.0)
	else:
		_drift_seconds = 0.0

	_suspend(dt, (speed - before) / dt, turn * speed)
	rpm = lerpf(rpm, 850.0 + ratio * 5350.0 + absf(throttle) * 650.0, 1.0 - exp(-8.0 * dt))

# Damped longitudinal and lateral transfer. Positive acceleration loads the
# rear, a right turn loads the left. Keep the physics collider on the road.
func _suspend(dt: float, acceleration: float, lateral_acceleration: float) -> void:
	var target := Vector2(acceleration / tuning.wheelbase, lateral_acceleration / tuning.track_width)
	target *= tuning.centre_height / 9.81
	var omega := tuning.suspension_rate
	var spring := (target - _transfer) * omega * omega
	_transfer_rate += (spring - _transfer_rate * 2.0 * tuning.damping_ratio * omega) * dt
	_transfer += _transfer_rate * dt
	var rear := clampf(0.5 + _transfer.x, 0.15, 0.85)
	var left := clampf(0.5 + _transfer.y, 0.1, 0.9)
	wheel_load = Vector4((1.0 - rear) * left, (1.0 - rear) * (1.0 - left), rear * left, rear * (1.0 - left))
	pitch = (rear - 0.5) * 0.17
	roll = (left - 0.5) * 0.14

func _powertrain(dt: float, throttle: float, handbrake: bool, request: bool, grip: float) -> void:
	var was_boosting := boosting
	boosting = request and throttle > 0.5 and speed > 2.0 and not handbrake and nitro > 0.0 and _time >= _boost_ready
	if boosting:
		nitro = maxf(0.0, nitro - tuning.nitro_per_second * dt)
	elif was_boosting:
		_boost_ready = _time + 0.8
	var cap := tuning.top_speed + (tuning.boost_speed if boosting else 0.0)
	var target := throttle * (cap if throttle >= 0.0 else tuning.reverse_speed)
	var rate := tuning.acceleration * grip * (1.0 - 0.25 * float(damage.front))
	if boosting:
		rate *= 1.6
	var front := wheel_load.x + wheel_load.y
	var brake_wear := lerpf(float(damage.back), float(damage.front), front)
	if handbrake:
		target = 0.0
		rate = (6.0 if absf(steering) > 0.2 else tuning.braking) * grip * (1.0 - tuning.brake_loss * float(damage.back))
	elif speed * throttle < 0:
		target = 0.0
		rate = tuning.braking * grip * absf(throttle) * (1.0 - tuning.brake_loss * brake_wear)
	elif absf(speed) > absf(target):
		rate = tuning.coast
	else:
		rate *= absf(throttle)
	speed = move_toward(speed, target, rate * dt)

func _award(kind: StringName, id: String, points: int, charge: float) -> void:
	score += points
	nitro = minf(100.0, nitro + charge)
	reward.emit(kind, id, points)

# Prune expired IDs only on a new event. Never displace a live cooldown to
# credit another hit if a malformed scene floods the pilot with colliders.
func _claim(history: Dictionary, id: String, cooldown: float) -> bool:
	if _time < history.get(id, 0.0):
		return false
	if history.size() >= 32:
		for key in history.keys():
			if history[key] <= _time:
				history.erase(key)
		if history.size() >= 32:
			return false
	history[id] = _time + cooldown
	return true

# Stable vehicle IDs only. The host validates actual passing geometry.
func near_miss(id: String) -> bool:
	if id.is_empty() or speed < 10.0 or _time < _risk_ready or not _claim(_passes, id, 4.0):
		return false
	_risk_ready = _time + 0.5
	_award(&"pass", id, 40, 10.0)
	return true

## Normal points outward from the obstacle. A hit from behind may damage the
## player but only a substantial player-initiated strike can earn a takedown.
func impact(id: String, normal: Vector3, other_velocity := Vector3.ZERO, rival := false) -> bool:
	normal.y = 0.0
	if normal.length_squared() < 0.01:
		return false
	normal = normal.normalized()
	var closing := -(velocity - other_velocity).dot(normal)
	if closing <= 0.0:
		return false
	var own := -velocity.dot(normal)
	var local := normal.rotated(Vector3.UP, -yaw)
	var zone := "front" if local.z >= 0 else "back"
	if absf(local.x) > absf(local.z):
		zone = "left" if local.x > 0 else "right"
	var knockback := minf(closing, maxf(0.0, own) + 4.0)
	velocity = (velocity + normal * knockback).limit_length(tuning.top_speed + tuning.boost_speed)
	speed = velocity.dot(Vector3.FORWARD.rotated(Vector3.UP, yaw))
	_risk_ready = _time + 1.0
	_drift_seconds = 0.0
	if closing < 2.0 or not _claim(_contacts, id, 0.75):
		return false
	damage[zone] = minf(1.0, float(damage[zone]) + closing / 42.0)
	collision.emit(zone, closing)
	if rival and not id.is_empty() and minf(own, closing) >= tuning.takedown_speed and own >= closing * 0.5:
		_award(&"takedown", id, 150, 0.0)
		return true
	return false
