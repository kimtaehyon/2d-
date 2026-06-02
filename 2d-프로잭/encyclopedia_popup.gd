# ==========================================
# encyclopedia_popup.gd (신규 생성 전체 코드)
# ==========================================
extends Control

@onready var grid_container = $Panel/HBoxContainer/LeftPage/ScrollContainer/GridContainer
@onready var big_sprite = $Panel/HBoxContainer/RightPage/ArtifactBigSprite
@onready var name_label = $Panel/HBoxContainer/RightPage/ArtifactNameLabel
@onready var desc_label = $Panel/HBoxContainer/RightPage/DescriptionLabel
@onready var close_button = $Panel/CloseButton

func _ready():
	close_button.pressed.connect(hide_popup)
	visible = false # 최초 실행 시 숨김
	
	# 도감 오픈 테스트를 위해 첫 상세 정보 페이지는 비워둡니다.
	_clear_detail_page()

func open():
	visible = true
	_populate_encyclopedia_list()

func hide_popup():
	visible = false
	_clear_detail_page()

# 상세 페이지 기본값(비어있음) 세팅
func _clear_detail_page():
	big_sprite.texture = null
	name_label.text = "유물을 선택해 주세요"
	desc_label.text = ""

# 왼쪽 페이지에 모든 유물 목록을 카드 형태로 출력
func _populate_encyclopedia_list():
	for child in grid_container.get_children():
		child.queue_free()
		
	# 데이터베이스에 정의된 모든 유물 검사
	for art_name in GameData.ARTIFACT_DB.keys():
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(100, 100)
		
		var is_unlocked = GameData.unlocked_artifacts.has(art_name)
		
		if is_unlocked:
			# [해금된 상태]: 컬러 이름과 실제 유물 아이콘 렌더링
			btn.text = art_name
			var art_info = GameData.ARTIFACT_DB.get(art_name)
			if art_info and ResourceLoader.exists(art_info.texture_path):
				btn.icon = load(art_info.texture_path)
				btn.expand_icon = true
			
			# 클릭 시 실제 정보 출력 연결
			btn.pressed.connect(func(): _show_artifact_detail(art_name, true))
		else:
			# [미해금 상태]: "???" 텍스트와 자물쇠/실루엣 표현
			btn.text = "???"
			# 클릭 시 미해금 알림 정보 출력 연결
			btn.pressed.connect(func(): _show_artifact_detail(art_name, false))
			
		grid_container.add_child(btn)

# 오른쪽 페이지에 상세 역사 설명 출력
func _show_artifact_detail(art_name: String, is_unlocked: bool):
	if is_unlocked:
		var art_info = GameData.ARTIFACT_DB.get(art_name)
		name_label.text = art_name
		desc_label.text = art_info.description
		
		if ResourceLoader.exists(art_info.texture_path):
			big_sprite.texture = load(art_info.texture_path)
	else:
		big_sprite.texture = null # 미해금 시 이미지는 숨김 (물음표 텍스처가 있다면 로드 가능)
		name_label.text = "???"
		desc_label.text = "아직 발견하지 못한 유물입니다."
