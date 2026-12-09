class_name AnimUtil
extends RefCounted
## Cria AnimationPlayers por código. Cada animação é uma trilha de "valor" que troca a
## propriedade `anim_step` (0/1) do dono: é o que faz as pernas do personagem andarem.

static func step_player(owner_node: Node, prop: String = "anim_step") -> AnimationPlayer:
	var ap := AnimationPlayer.new()
	ap.name = "Anim"
	owner_node.add_child(ap)       # o root_node padrão do AnimationPlayer é o pai
	var lib := AnimationLibrary.new()
	lib.add_animation("idle", _anim(prop, 1.0, 1))
	lib.add_animation("walk", _anim(prop, 0.25, 2))
	lib.add_animation("run", _anim(prop, 0.17, 2))
	ap.add_animation_library("", lib)
	ap.play("idle")
	return ap

static func _anim(prop: String, length: float, steps: int) -> Animation:
	var a := Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR
	var tr := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(tr, NodePath(".:" + prop))
	a.value_track_set_update_mode(tr, Animation.UPDATE_DISCRETE)
	a.track_set_interpolation_type(tr, Animation.INTERPOLATION_NEAREST)
	for i in range(steps):
		a.track_insert_key(tr, length * float(i) / float(steps), i)
	return a

## Animação de pisca (0/1) em loop numa propriedade do dono (usada nos menus).
static func blink_player(owner_node: Node, prop: String, period: float) -> AnimationPlayer:
	var ap := AnimationPlayer.new()
	ap.name = "BlinkAnim"
	owner_node.add_child(ap)
	var a := Animation.new()
	a.length = period
	a.loop_mode = Animation.LOOP_LINEAR
	var tr := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(tr, NodePath(".:" + prop))
	a.value_track_set_update_mode(tr, Animation.UPDATE_DISCRETE)
	a.track_set_interpolation_type(tr, Animation.INTERPOLATION_NEAREST)
	a.track_insert_key(tr, 0.0, 1)
	a.track_insert_key(tr, period * 0.5, 0)
	var lib := AnimationLibrary.new()
	lib.add_animation("blink", a)
	ap.add_animation_library("", lib)
	ap.play("blink")
	return ap
