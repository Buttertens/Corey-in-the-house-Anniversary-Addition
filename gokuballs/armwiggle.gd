extends SkeletonModifier3D

var posey := {}
var oomph := 0.0
var bonez := {}

func _ready() -> void:
	var rattly := get_skeleton()
	for i in rattly.get_bone_count():
		bonez[rattly.get_bone_name(i)] = [i, rattly.get_bone_global_rest(i).basis.get_rotation_quaternion(), rattly.get_bone_rest(i).basis.get_rotation_quaternion()]

func twisty(e: Vector3) -> Quaternion:
	return Quaternion(Vector3.UP, deg_to_rad(e.z)) * Quaternion(Vector3.BACK, deg_to_rad(-e.y)) * Quaternion(Vector3.RIGHT, deg_to_rad(e.x))

func _process_modification_with_delta(_delta: float) -> void:
	if oomph <= 0.001:
		return
	var rattly := get_skeleton()
	for who in posey:
		var b: Array = bonez[who]
		var want: Quaternion = b[2] * (b[1].inverse() * twisty(posey[who]) * b[1])
		rattly.set_bone_pose_rotation(b[0], rattly.get_bone_pose_rotation(b[0]).slerp(want.normalized(), oomph))
