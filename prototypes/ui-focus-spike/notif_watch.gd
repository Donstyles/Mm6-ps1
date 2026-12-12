# PROTOTYPE - NOT FOR PRODUCTION
# Records window and application focus notifications into a shared array.
class_name NotifWatch
extends Node

var sink: Array[String]


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT: sink.append("APP_FOCUS_OUT")
		NOTIFICATION_APPLICATION_FOCUS_IN: sink.append("APP_FOCUS_IN")
		NOTIFICATION_WM_WINDOW_FOCUS_OUT: sink.append("WM_FOCUS_OUT")
		NOTIFICATION_WM_WINDOW_FOCUS_IN: sink.append("WM_FOCUS_IN")
