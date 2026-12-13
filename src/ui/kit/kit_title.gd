## Rule 35's title: one line of words in the title voice (a screen's title, the name at the head of
## an inspection panel or a notice), from the `title` look rows. It takes no focus. The title face
## keeps its size at every text size and under plain lettering.
@tool
class_name KitTitle
extends KitLettered


## The kind's name, a row of the look rows.
func piece_kind() -> StringName:
	return &"title"
