
extends Node

signal all_gates_completed

var completed_gates: Array[int] = []
var total_gates: int = 3

var final_gate: Node2D
var final_gate_blocker: StaticBody2D
var exit_light: PointLight2D
var exit_particles: GPUParticles2D


func _ready() -> void:
	final_gate = get_tree().current_scene.find_child(
		"FinalGate", true, false
	) as Node2D

	if final_gate == null:
		push_error("FinalGate tidak ditemukan!")
		return

	final_gate_blocker = final_gate.find_child(
		"GateBlocker", true, false
	) as StaticBody2D

	exit_light = final_gate.find_child(
		"PointLight2D", true, false
	) as PointLight2D

	exit_particles = final_gate.find_child(
		"GPUParticles2D", true, false
	) as GPUParticles2D

	if final_gate_blocker == null:
		push_error("GateBlocker pada FinalGate tidak ditemukan!")

	# Efek belum aktif sebelum semua gerbang selesai.
	if exit_light != null:
		exit_light.enabled = false

	if exit_particles != null:
		exit_particles.emitting = false


func register_gate_completed(gate_number: int) -> void:
	if gate_number < 1 or gate_number > total_gates:
		push_warning("Nomor gerbang tidak valid.")
		return

	if completed_gates.has(gate_number):
		return

	completed_gates.append(gate_number)

	print(
		"Progres gerbang: ",
		completed_gates.size(),
		"/",
		total_gates
	)

	if completed_gates.size() >= total_gates:
		unlock_final_gate()


func unlock_final_gate() -> void:
	if final_gate_blocker != null:
		final_gate_blocker.queue_free()
		final_gate_blocker = null

	if exit_light != null:
		exit_light.enabled = true

	if exit_particles != null:
		exit_particles.emitting = true

	print("Semua gerbang selesai!")
	print("Gerbang terakhir telah terbuka.")

	all_gates_completed.emit()
