# visitor.gd
extends CharacterBody2D
signal observing_finished(visitor_node)
#문에 도착했을 때 마스터 씬에 알릴 신호
signal reached_door(visitor_node)
#지금 걷는 목적지가 문인지 판별하는 변수
var is_going_to_door: bool = false
@export var speed: float = 80.0 # 걷는 속도
@onready var sprite = $Sprite

var target_position: Vector2 = Vector2.ZERO
var is_moving: bool = false
var char_types: Array[String] = ["boy", "girl", "grandpa"]
var my_type: String = "boy"
var current_floor: int = 1

func _ready():
	# 성별/나이 중 무작위로 하나를 뽑습니다. (예: "grandpa")
	my_type = char_types.pick_random()
	# 뽑힌 캐릭터의 idle 애니메이션을 켭니다 (예: "grandpa_idle")
	sprite.play(my_type + "_idle")

# 외부(마스터 씬)에서 관객에게 목적지를 지정해 주는 함수
func walk_to(target_pos: Vector2, to_door: bool = false) -> void:
	target_position = Vector2(target_pos.x, GameData.FLOOR_Y[current_floor])
	is_going_to_door = to_door # 문으로 향하는 중인지 기록
	is_moving = true
	sprite.play(my_type + "_walk")
	
	if target_position.x < global_position.x:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
	

func _physics_process(delta):
	if not is_moving:
		return
		
	# 목적지를 향해 조금씩 이동
	global_position = global_position.move_toward(target_position, speed * delta)
	
	# 목적지에 매우 가까워졌다면 (거리 5픽셀 미만)
	if global_position.distance_to(target_position) < 5.0:
		_arrive_at_destination()

# 목적지에 도착했을 때 실행되는 함수
func _arrive_at_destination():
	is_moving = false
	if is_going_to_door:
		# ──────────────── [문 도착 연출: 페이드 아웃] ────────────────
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 0.8) # 0.8초 동안 투명해집니다.
		await tween.finished
		
		# 완전히 투명해지면 마스터 씬에 층 이동 신호를 전송합니다.
		reached_door.emit(self)
		# ──────────────────────────────────────────────────────────
	else:
		# 기존 책상 도착 시 3초간 감상하는 로직
		sprite.play(my_type + "_idle")
		await get_tree().create_timer(3.0).timeout
		observing_finished.emit(self)
func fade_in() -> void:
	is_going_to_door = false # "문으로 가던 기억"을 확실하게 지웁니다.
	is_moving = false        # 걷기 상태를 일단 안전하게 꺼줍니다.
	modulate.a = 0.0 # 투명한 상태로 시작
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.8) # 0.8초 동안 선명해집니다.
