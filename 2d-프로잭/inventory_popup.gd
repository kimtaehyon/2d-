# ==========================================
# inventory_popup.gd (전체 코드 버전)
# ==========================================
extends Control

@onready var grid_container = $Panel/ScrollContainer/GridContainer
@onready var remove_button = $Panel/RemoveButton
@onready var close_button = $Panel/CloseButton

# 현재 유물을 배치하려는 대상 전시대의 ID를 임시 저장할 변수
var current_stand_id: String = ""

# 외부(main_game.gd)로 유물 선택/해제 정보를 전달할 신호들
signal artifact_selected(stand_id: String, art_name: String)
signal artifact_removed(stand_id: String)

func _ready():
	close_button.pressed.connect(hide_popup)
	remove_button.pressed.connect(_on_remove_pressed)
	
	# 게임 시작 시에는 팝업창을 안 보이게 숨깁니다.
	visible = false

# 어떤 전시대가 나를 호출했는지 stand_id를 받아서 열립니다.
func open(stand_id: String):
	current_stand_id = stand_id
	visible = true
	_populate_inventory()

func hide_popup():
	visible = false

# 플레이어가 해금한 유물 목록을 기반으로 버튼들을 생성합니다.
func _populate_inventory():
	# 기존에 동적으로 생성된 버튼 청소
	for child in grid_container.get_children():
		child.queue_free()
		
	# GameData에 저장되어 있는 획득한 유물 리스트를 하나씩 검사
	for art_name in GameData.unlocked_artifacts:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(110, 110)
		
		# ──────────────── [중복 전시 방지 핵심 로직] ────────────────
		# 1. 현재 이 책상(전시대)에 이미 전시되어 있는 유물이 무엇인지 확인합니다.
		var current_placed_item = GameData.placed_artifacts.get(current_stand_id, "")
		
		# 2. 이 유물이 박물관 어딘가에 전시되어 있는지 확인합니다.
		var is_already_displayed = GameData.placed_artifacts.values().has(art_name)
		
		# 3. 다른 곳에 전시 중이면서, '현재 이 책상에 올라간 유물'이 아니라면 전시를 막습니다.
		if is_already_displayed and art_name != current_placed_item:
			btn.text = art_name + "\n(전시 중)"
			btn.disabled = true # 버튼 클릭 불가능하게 비활성화
		else:
			# 전시 가능한 상태라면 정상 클릭 가능하게 설정
			btn.text = art_name
			btn.pressed.connect(func(): _on_artifact_selected(art_name))
		# ──────────────────────────────────────────────────────────
		
		# 유물 비주얼 DB에서 텍스처 정보 가져와 버튼 아이콘으로 등록
		var art_info = GameData.ARTIFACT_DB.get(art_name)
		if art_info and ResourceLoader.exists(art_info.texture_path):
			btn.icon = load(art_info.texture_path)
			btn.expand_icon = true
			
		grid_container.add_child(btn)

# 특정 유물 버튼을 눌렀을 때
func _on_artifact_selected(art_name: String):
	# 어떤 전시대에 어떤 유물을 올렸는지 마스터 씬으로 신호를 쏩니다.
	artifact_selected.emit(current_stand_id, art_name)
	hide_popup()

# 전시 해제 버튼을 눌렀을 때
func _on_remove_pressed():
	# 어떤 전시대의 유물을 비울 것인지 마스터 씬으로 신호를 쏩니다.
	artifact_removed.emit(current_stand_id)
	hide_popup()
