# PROTOTYPE - NOT FOR PRODUCTION
# Probe P13 of ADR-0010: a creature's lunge of 2.5 m in 0.2 s under the cap of 12 pieces (1.2 m) a
# frame, the cut-off rest carried into the next frame (review Name 12). Steps 1/60, 0.1 and 0.2 s,
# on a floor and up 0.4 m stairs; the end must not depend on the step.
# Run: timeout 120 godot --headless --fixed-fps 60 --path . -s res://lunge.gd
extends SceneTree
const Geom := preload("res://geom.gd")
const Mover := preload("res://mover.gd")
const CAP := 1.2

func _initialize() -> void:
	for ground in ["floor", "stairs"]:
		var ends := []
		for dt in [1.0 / 60.0, 1.0 / 30.0, 0.1, 0.2]:
			var sp := PhysicsServer3D.space_create()
			var g := Geom.new()
			g.add_mesh(sp, Geom.floor_faces(-5, -3, 20, 3, 0.0))
			if ground == "stairs":
				for k in range(1, 6):
					g.add_mesh(sp, Geom.box_faces(Vector3(1 + 0.6 * (k - 1), 0, -3), Vector3(1 + 0.6 * k, 0.4 * k, 3)))
				g.add_mesh(sp, Geom.box_faces(Vector3(4, 0, -3), Vector3(12, 2.0, 3)))
			var m := Mover.new(PhysicsServer3D.space_get_direct_state(sp))
			m.feet = Vector3(0, 0, 0)
			m.last_ground = m.feet
			m.walk(0.0, Vector3.ZERO)
			var speed := 2.5 / 0.2
			var t := 0.0
			var carry := 0.0
			var frames := 0
			var capped := 0
			var done_frame := -1
			while frames < 40:
				var lunge_t := clampf(0.2 - t, 0.0, dt)
				var want := speed * lunge_t + carry
				var take := minf(want, CAP)
				if take < want:
					capped += 1
				carry = want - take
				if take > 0.0:
					m.step(dt, Vector3(take / dt, 0, 0))
				else:
					m.step(dt, Vector3.ZERO)
				t += dt
				frames += 1
				if done_frame < 0 and t >= 0.2 - 1e-9 and carry <= 1e-9:
					done_frame = frames
			ends.append(m.feet)
			print("P13|%s|dt=%.4f|end=(%.4f,%.4f)|frames capped=%d|lunge done after %.3f s" % [ground, dt, m.feet.x, m.feet.y, capped, done_frame * dt])
			g.free_all()
			PhysicsServer3D.free_rid(sp)
		var spread := 0.0
		for a in ends:
			for b in ends:
				spread = maxf(spread, (a as Vector3).distance_to(b))
		print("P13|%s|end spread across steps=%.4f m" % [ground, spread])
	quit()
