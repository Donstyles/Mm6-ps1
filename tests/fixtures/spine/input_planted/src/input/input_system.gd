extends RefCounted

func mode() -> Input.MouseMode:  # OK
	var down: bool = Input.is_joy_button_pressed(0, JOY_BUTTON_A)  # I11
	return Input.MOUSE_MODE_CAPTURED  # OK
