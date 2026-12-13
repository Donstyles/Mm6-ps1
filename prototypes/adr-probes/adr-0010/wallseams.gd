# PROTOTYPE - NOT FOR PRODUCTION
# Probe P12 of ADR-0010: sliding along a wall built of many coplanar quads (seams every 0.5 m), at
# 30 degrees, 10 start offsets x 6 step lengths, with and without the walker's 2 mm back-off retry.
# Run: timeout 300 godot --headless --fixed-fps 60 --path . -s res://wallseams.gd
extends SceneTree
const Geom := preload("res://geom.gd")
const Mover := preload("res://mover.gd")
const DTS := [1.0 / 240.0, 1.0 / 144.0, 1.0 / 60.0, 1.0 / 30.0, 0.1, 0.2]

func _initialize() -> void:
	for retry in [false, true]:
		var stops := 0
		var runs := 0
		var retries := 0
		var worst_short := 0.0
		for k in 10:
			for dt in DTS:
				var sp := PhysicsServer3D.space_create()
				var g := Geom.new()
				g.add_mesh(sp, Geom.floor_faces(-5, -2, 8, 30, 0.0))
				var w := PackedVector3Array()
				for i in 64:
					var z0 := -2.0 + 0.5 * i
					Geom.quad(w, Vector3(5, 0, z0), Vector3(5, 0, z0 + 0.5), Vector3(5, 3, z0 + 0.5), Vector3(5, 3, z0))
				g.add_mesh(sp, w)
				var m := Mover.new(PhysicsServer3D.space_get_direct_state(sp))
				m.retry_on_seam = retry
				m.feet = Vector3(4.0, 0, 0.05 * k)
				m.last_ground = m.feet
				m.walk(0.0, Vector3.ZERO)
				var vel := Vector3(1, 0, 1.7320508).normalized() * 5.0
				var n := int(round(4.0 / dt))
				for i in n:
					m.step(dt, vel)
				var expect := 0.05 * k + (4.0 - 0.2) * vel.z   # about 0.2 s to reach the wall, then along it at full z speed
				var short := expect - m.feet.z
				runs += 1
				if short > 0.5:
					stops += 1
				worst_short = maxf(worst_short, short)
				retries += m.seam_retries
				g.free_all()
				PhysicsServer3D.free_rid(sp)
		print("P12|retry=%s|runs=%d|runs ending over 0.5 m short=%d|worst short=%.3f m|retries used=%d" % [retry, runs, stops, worst_short, retries])
	quit()
