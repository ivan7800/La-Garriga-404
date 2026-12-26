extends Resource
## El Passeig pilot. Distances in metres, time in seconds, angles in radians.
@export_group("Powertrain")
@export_range(5.0, 60.0) var top_speed := 28.0
@export_range(1.0, 10.0) var reverse_speed := 6.0
@export_range(1.0, 15.0) var acceleration := 8.0
@export_range(1.0, 25.0) var braking := 14.0
@export_range(0.1, 6.0) var coast := 3.2

@export_group("Handling")
@export_range(1.5, 4.0) var wheelbase := 2.77
@export_range(0.1, 0.8) var steering_lock := 0.52
@export_range(1.0, 10.0) var steering_rate := 4.2
@export_range(2.0, 20.0) var grip := 12.0
@export_range(0.0, 0.5) var wet_loss := 0.32
@export_group("Suspension")
@export_range(0.25, 0.8) var centre_height := 0.48
@export_range(1.2, 2.0) var track_width := 1.62
@export_range(4.0, 20.0) var suspension_rate := 12.0
@export_range(0.5, 1.2) var damping_ratio := 0.8
@export_range(0.0, 0.3) var load_sensitivity := 0.18
@export_range(0.0, 0.5) var side_grip_loss := 0.24
@export_range(0.0, 0.6) var brake_loss := 0.4

@export_group("Overdrive")
@export_range(1.0, 15.0) var boost_speed := 7.0
@export_range(1.0, 100.0) var nitro_per_second := 28.0
@export_range(1.0, 30.0) var takedown_speed := 12.0
