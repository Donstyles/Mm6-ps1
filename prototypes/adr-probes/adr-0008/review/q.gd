# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
var m_inactive: RID; var m_empty: RID; var m_emptymesh: RID; var n := 0
func _initialize():
	m_inactive = NavigationServer3D.map_create()
	NavigationServer3D.map_set_use_async_iterations(m_inactive, false)
	m_empty = NavigationServer3D.map_create(); NavigationServer3D.map_set_active(m_empty, true)
	NavigationServer3D.map_set_use_async_iterations(m_empty, false)
	m_emptymesh = NavigationServer3D.map_create(); NavigationServer3D.map_set_active(m_emptymesh, true)
	NavigationServer3D.map_set_use_async_iterations(m_emptymesh, false)
	var r := NavigationServer3D.region_create()
	NavigationServer3D.region_set_use_async_iterations(r, false)
	NavigationServer3D.region_set_navigation_mesh(r, NavigationMesh.new())
	NavigationServer3D.region_set_map(r, m_emptymesh)
	# region on inactive map
	var r2 := NavigationServer3D.region_create()
	NavigationServer3D.region_set_navigation_mesh(r2, NavigationMesh.new())
	NavigationServer3D.region_set_map(r2, m_inactive)
	print("t0 inactive=%d empty=%d emptymesh=%d" % [NavigationServer3D.map_get_iteration_id(m_inactive), NavigationServer3D.map_get_iteration_id(m_empty), NavigationServer3D.map_get_iteration_id(m_emptymesh)])
func _physics_process(_d):
	n += 1
	print("tick%d inactive=%d empty=%d emptymesh=%d" % [n, NavigationServer3D.map_get_iteration_id(m_inactive), NavigationServer3D.map_get_iteration_id(m_empty), NavigationServer3D.map_get_iteration_id(m_emptymesh)])
	if n == 5: quit()
	return false
