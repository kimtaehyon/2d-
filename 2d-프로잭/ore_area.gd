# ore_area.gd
extends Area2D

# 인스펙터 창에서 한 단계를 부수는 데 필요한 클릭 수를 자유롭게 조절할 수 있습니다.
@export var clicks_per_stage: int = 3
@export var coingain_scene: PackedScene

var current_clicks: int = 0  # 현재 단계에서 누른 클릭 횟수
var current_stage: int = 0   # 현재 파괴 단계 (애니메이션 프레임 번호)
var is_broken: bool = false

@onready var animated_sprite = $OreSprite
@onready var respawn_timer = $"../RespawnTimer"

func _ready():
	animated_sprite.frame = 0
	animated_sprite.stop()
	respawn_timer.timeout.connect(_on_respawn_timer_timeout)

func _input_event(viewport, event, shape_idx):
	# 마우스 왼쪽 버튼이 눌렸을 때만 광석 클릭 실행!
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_on_ore_clicked()

# 클릭할 때마다 실행되는 함수
func _on_ore_clicked():
	if is_broken:
		return
		
	# 1. 클릭 횟수를 1 올립니다.
	current_clicks += 1
	# --- [돈 획득 텍스트 소환] ---
	spawn_money_text()
	# 2. 지정된 클릭 횟수(예: 3회)에 도달하면 다음 파괴 단계로 넘어갑니다.
	if current_clicks >= clicks_per_stage:
		current_clicks = 0 # 클릭 횟수 초기화
		advance_damage_stage() # 단계 진행 함수 호출
		
func spawn_money_text():
	if coingain_scene:
		# coingain.tscn 파일을 똑같이 복제해서 메모리에 올립니다.
		var text_instance = coingain_scene.instantiate()
		# 글씨 내용을 "+10 ₩"으로 설정
		text_instance.text = "+1000 ₩"
		
		# 화면(부모 노드)에 복제본을 자식으로 추가하여 보이게 만듭니다.
		get_parent().add_child(text_instance)
		
		# 소환할 위치 (마우스 클릭 위치) 설정
		text_instance.global_position = global_position - Vector2(50, 80)
		
		# 실제 전역 금고에 10원 저축하기 코드
		GameData.add_gold(1000)


# 파괴 단계를 실제로 한 단계 올리는 함수
func advance_damage_stage():
	current_stage += 1
	var total_frames = animated_sprite.sprite_frames.get_frame_count("default")
	
	if current_stage < total_frames - 1:
		animated_sprite.frame = current_stage
	elif current_stage == total_frames - 1:
		# 마지막 프레임(완전히 부서진 잔해)에 도달한 경우
		animated_sprite.frame = current_stage
		break_ore()

# 완전히 광석이 파괴되었을 때
func break_ore():
	is_broken = true
	respawn_timer.start()

# 타이머가 끝나서 광석이 재생성될 때
func _on_respawn_timer_timeout():
	current_clicks = 0 # 클릭 횟수 리셋
	current_stage = 0  # 단계 리셋
	is_broken = false
	animated_sprite.frame = 0
