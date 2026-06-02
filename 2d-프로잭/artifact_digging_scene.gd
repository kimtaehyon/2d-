# artifact_digging_scene.gd
extends Control

@onready var grid_container = $GridContainer
@onready var tickets_label = $TicketsLabel
@onready var buy_button = $BuyTicketsButton
@onready var result_label = $ResultLabel

# 발굴할 수 있는 유물 리스트
var artifact_pool = ["빗살무늬토기 깊은바리", "비파형동검", "청자 상감 여지 국화무늬 대접"]

func _ready():
	# UI 초기화 및 글로벌 신호 연결
	_update_tickets_ui(GameData.dig_tickets)
	GameData.tickets_changed.connect(_update_tickets_ui)
	buy_button.pressed.connect(_on_buy_button_pressed)
	
	# 25개 자식 타일들의 시그널 감지하도록 자동 연결
	for tile in grid_container.get_children():
		tile.artifact_found.connect(_on_artifact_found)
		
	# 첫 게임 세팅
	start_new_round()

# 새로운 발굴 라운드 시작 (유물 숨기기)
func start_new_round():
	result_label.text = "" 
	
	# 모든 타일 초기화
	var tiles = grid_container.get_children()
	for tile in tiles:
		tile.reset_tile()
		
	# 25칸 중 무작위 1칸 골라 무작위 유물 숨기기
	var random_index = randi() % tiles.size()
	var random_artifact = artifact_pool[randi() % artifact_pool.size()]
	
	tiles[random_index].item_underneath = random_artifact
	print("디버그: 유물이 " + str(random_index) + "번 타일에 숨겨졌습니다!")

# 유물을 성공적으로 발견했을 때
func _on_artifact_found(art_name: String):
	result_label.text = "🎉 " + art_name + " 발견! 🎉\n(잠시 후 새로운 발굴이 시작됩니다)"
	
	# 금고에 유물 저장
	GameData.unlock_artifact(art_name)
	
	# 2.5초 대기 후 자동으로 보드 리셋하고 새 게임 시작
	await get_tree().create_timer(2.5).timeout
	start_new_round()

# 발굴권 구매 버튼 눌렀을 때
func _on_buy_button_pressed():
	if GameData.buy_tickets():
		print("구매 성공!")
	else:
		result_label.text = "자금이 부족합니다! (₩200 필요)"
		await get_tree().create_timer(1.5).timeout
		if result_label.text == "자금이 부족합니다! (₩200 필요)":
			result_label.text = ""

func _update_tickets_ui(new_tickets: int):
	tickets_label.text = "남은 발굴권: " + str(new_tickets)
