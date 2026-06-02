# ==========================================
# main_game.gd (수정된 전체 코드 버전)
# ==========================================
extends Control
const VISITOR_SCENE = preload("res://visitor.tscn")
# 화면에 실제 소환된 관람객 노드들을 담아둘 배열
var active_visitors: Array = []
# 제어할 화면 노드들을 불러옵니다.
@onready var museum_view = $MuseumView
@onready var ore_mining_scene = $OreMiningScene
@onready var artifact_digging_scene = $ArtifactDiggingScene # 발굴장 씬 불러오기

@onready var display_stand_1 = $MuseumView/DisplayStand1 # 박물관 내부로 이동된 전시대
@onready var inventory_popup = $InventoryPopup           # 유물 선택 팝업창

# 박물관 화면의 버튼들
@onready var go_mining_button = $MuseumView/GoMiningButton
@onready var go_digging_button = $MuseumView/GoDiggingButton

# 광산 화면의 돌아가기 버튼
@onready var back_to_museum_button = $OreMiningScene/BackButton
@onready var back_from_digging_button = $ArtifactDiggingScene/BackButton # 발굴장 뒤로가기

# 자금 표시 레이블 노드 불러오기
@onready var gold_label = $MuseumView/GoldLabel
@onready var mine_gold_label = $OreMiningScene/MineGoldLabel
@onready var dig_gold_label = $ArtifactDiggingScene/DigGoldLabel
@onready var popularity_label = $MuseumView/PopularityLabel
@onready var visitors_label = $MuseumView/VisitorsLabel

@onready var book_button = $MuseumView/BookButton
@onready var encyclopedia_popup = $EncyclopediaPopup

func _ready():
	# 게임이 처음 켜지면 '박물관'만 보여주고 광산은 숨깁니다.
	show_view("museum")
	
	# 1. 게임 시작 시 현재 소지금액을 화면에 표시합니다 (처음엔 0원)
	_update_gold_ui(GameData.current_gold)
	
	# 2. GameData에서 돈이 바뀌었다는 신호가 오면 화면 자동 갱신
	GameData.gold_changed.connect(_update_gold_ui)
	
	# 버튼 클릭 시그널들을 연결합니다.
	go_mining_button.pressed.connect(_on_go_mining_pressed)
	back_to_museum_button.pressed.connect(_on_back_to_museum_pressed)
	book_button.pressed.connect(func(): encyclopedia_popup.open())
	
	# 발굴 버튼 비활성화를 해제(false)하고, 발굴장 이동 및 돌아가기 버튼 시그널을 연결합니다.
	go_digging_button.disabled = false 
	go_digging_button.pressed.connect(_on_go_digging_pressed)
	back_from_digging_button.pressed.connect(_on_back_from_digging_pressed)
	
	# 전시용 시그널 연결
	# 1. 전시대가 클릭되면 인벤토리 팝업을 열어줍니다.
	for i in range(1, 4):
			var stand = museum_view.get_node_or_null("DisplayStand" + str(i))
			if stand:
				stand.stand_clicked.connect(_on_display_stand_clicked)
	
	# 2. 팝업창에서 유물을 선택하거나 해제했을 때 처리할 함수들을 연결합니다.
	inventory_popup.artifact_selected.connect(_on_popup_artifact_selected)
	inventory_popup.artifact_removed.connect(_on_popup_artifact_removed)
	
	# ──────────────── [인지도 초당 생산 타이머 시작] ────────────────
	var popularity_timer = Timer.new()
	popularity_timer.wait_time = 1.0 # 1초마다 작동
	popularity_timer.autostart = true
	# 1초마다 GameData의 인지도 상승 함수를 호출합니다.
	popularity_timer.timeout.connect(func(): GameData.generate_passive_popularity())
	add_child(popularity_timer)
	
	# ──────────────── [인지도 및 관객 UI 연결 및 초기값 세팅] ────────────────
	_update_popularity_ui(GameData.current_popularity)
	_update_visitors_ui(GameData.current_visitors)
	GameData.popularity_changed.connect(_update_popularity_ui)
	GameData.visitors_changed.connect(_update_visitors_ui)


func _update_gold_ui(new_gold: int):
	# 화면의 돈 표시 텍스트를 실시간 금액으로 갱신하는 함수
	gold_label.text = "소지 자금: ₩ " + str(new_gold)      # 박물관 돈 갱신
	mine_gold_label.text = "소지 자금: ₩ " + str(new_gold) # 광산 돈 갱신
	dig_gold_label.text = "소지 자금: ₩ " + str(new_gold)  # 발굴장 돈 갱신

# 화면 전환을 담당하는 핵심 함수
func show_view(view_name: String):
	museum_view.visible = false
	ore_mining_scene.visible = false
	artifact_digging_scene.visible = false
	
	# 선택한 화면만 켜기
	match view_name:
		"museum":
			museum_view.visible = true
		"mining":
			ore_mining_scene.visible = true
		"digging": 
			artifact_digging_scene.visible = true

# 박물관에서 [광산 가기]를 눌렀을 때
func _on_go_mining_pressed():
	show_view("mining")
	museum_view.process_mode = PROCESS_MODE_DISABLED

# 광산에서 [박물관으로 돌아가기]를 눌렀을 때
func _on_back_to_museum_pressed():
	show_view("museum")
	museum_view.process_mode = PROCESS_MODE_INHERIT

# 박물관에서 [유물 발굴하기]를 눌렀을 때
func _on_go_digging_pressed():
	show_view("digging")
	museum_view.process_mode = PROCESS_MODE_DISABLED

# 발굴장에서 [박물관으로 돌아가기]를 눌렀을 때
func _on_back_from_digging_pressed():
	show_view("museum")
	museum_view.process_mode = PROCESS_MODE_INHERIT

# 전시대를 클릭했을 때 호출되어 팝업을 엽니다.
func _on_display_stand_clicked(stand_id: String):
	inventory_popup.open(stand_id)

# 팝업에서 유물을 선택했을 때 GameData에 반영합니다.
func _on_popup_artifact_selected(stand_id: String, art_name: String):
	GameData.place_artifact(stand_id, art_name)

# 팝업에서 전시 해제를 선택했을 때 GameData에 반영합니다.
func _on_popup_artifact_removed(stand_id: String):
	GameData.remove_artifact(stand_id)
	
func _update_popularity_ui(new_pop: int):
	popularity_label.text = "총 인지도: " + str(new_pop)

func _update_visitors_ui(new_vis: int):
	visitors_label.text = "관람객 수: " + str(new_vis) + "명"
	# 화면상의 관람객 수를 데이터에 맞춤 조율합니다.
	_adjust_visitor_count(new_vis)

# 1. 8개의 전시대 노드 위치를 추적하여 발 받침(목적지) 좌표 리스트를 생성하는 함수
func _get_stand_positions() -> Array[Vector2]:
	var list: Array[Vector2] = []
	for i in range(1, 4):
		var stand = museum_view.get_node_or_null("DisplayStand" + str(i))
		if stand and stand.is_visible_in_tree():
			# [수정] 에디터 크기 버그 방지를 위해, 늘어난 size.x 대신 고정된 책상 절반 크기(70px)를 강제로 더해줍니다.
			var center_x = stand.global_position.x + 70.0 
			var standing_offset = Vector2(center_x, stand.global_position.y + 50)
			list.append(standing_offset)
	return list

# 2. 데이터상의 목표 인원수에 맞게 실제 관람객을 소환해 주는 함수
func _adjust_visitor_count(target_count: int):
	# 현재 돌아다니는 관객이 목표 인원보다 적다면, 그 차이만큼 추가로 소환합니다.
	while active_visitors.size() < target_count:
		_spawn_new_visitor()

# 3. 새로운 관객 1명을 입구에 소환하고 무한 배회 신호(observing_finished)를 연결하는 함수
func _spawn_new_visitor():
	var visitor_instance = VISITOR_SCENE.instantiate()
	
	# 1~3층 중 무작위 층을 정해 줍니다.
	var start_floor = [1, 2, 3].pick_random()
	visitor_instance.current_floor = start_floor
	
	# 그 층의 우측 문 좌표로 소환 위치를 잡아줍니다.
	visitor_instance.global_position = GameData.DOORS[start_floor]
	
	visitor_instance.observing_finished.connect(_on_visitor_finished_observing)
	# [추가] 관객이 문에 무사히 도달해 사라졌을 때 호출될 함수를 연결합니다.
	visitor_instance.reached_door.connect(_on_visitor_reached_door)
	
	visitor_instance.observing_finished.connect(_on_visitor_finished_observing)
	museum_view.add_child(visitor_instance)
	active_visitors.append(visitor_instance)
	
	_assign_new_target(visitor_instance)

# 4. 특정 관객에게 8개의 전시대 중 무작위 한 곳을 새 목적지로 골라 이동시키는 함수
func _assign_new_target(visitor_node):
	var stands = _get_stand_positions()
	if stands.is_empty():
		return
		
	var my_floor_stands: Array[Vector2] = []
	
	for pos in stands:
		# ──────────────── [가장 가까운 층 판별 알고리즘] ────────────────
		# 각 층의 실제 높이(210, 460, 710)와 이 책상 좌표 사이의 거리를 구합니다.
		var dist_to_3F = abs(pos.y - GameData.FLOOR_Y[3])
		var dist_to_2F = abs(pos.y - GameData.FLOOR_Y[2])
		var dist_to_1F = abs(pos.y - GameData.FLOOR_Y[1])
		
		var stand_floor = 1
		# 세 거리 중 가장 짧은 거리를 가진 층을 해당 책상의 층으로 확정합니다.
		if dist_to_3F < dist_to_2F and dist_to_3F < dist_to_1F:
			stand_floor = 3
		elif dist_to_2F < dist_to_3F and dist_to_2F < dist_to_1F:
			stand_floor = 2
		else:
			stand_floor = 1
			
		if stand_floor == visitor_node.current_floor:
			my_floor_stands.append(pos)
			
	if my_floor_stands.is_empty():
		# ──────────────── [산책 모드: 3층 등 전시대가 없는 곳 배회] ────────────────
		# 가로 100픽셀 ~ 1000픽셀 사이의 무작위 복도 바닥 좌표를 목적으로 찍어줍니다.
		var stroll_x = randf_range(100.0, 1000.0)
		var stroll_target = Vector2(stroll_x, GameData.FLOOR_Y[visitor_node.current_floor])
		
		# 관객에게 저곳으로 한가롭게 산책하라고 명령합니다.
		visitor_node.walk_to(stroll_target)
		return # 산책 목적지를 주었으므로 함수 종료
		
	var random_target = my_floor_stands.pick_random()
	
	# ──────────────── [겹침 방지: 랜덤 오차 추가] ────────────────
	# 책상 중앙을 기준으로 좌우로 -45픽셀 ~ +45픽셀 사이의 무작위 분산 값을 줍니다.
	var random_offset_x = randf_range(-45.0, 45.0)
	var final_target = random_target + Vector2(random_offset_x, 0)
	# ──────────────── [맵탈출 방지: 안전 마지노선 구축] ────────────────
	# 가로(X) 좌표가 최소 50픽셀(좌측 계단선) ~ 최대 1100픽셀(우측 문 안쪽) 사이로 고정되도록 제한합니다.
	final_target.x = clamp(final_target.x, 50.0, 1100.0)
	# 분산 처리된 최종 목적지로 걷게 만듭니다.
	visitor_node.walk_to(final_target)
	# ──────────────────────────────────────────────────────────

# [시그널 수신부] 관객이 목적지에 도착해 3초 동안 관람을 마치고 새 좌표를 달라고 아우성칠 때
func _on_visitor_finished_observing(visitor_node):
	# 30% 확률로 층간 이동을 하겠다고 결정합니다.
	if randf() < 0.3:
		# 자신이 속한 층의 우측 문 좌표를 얻어옵니다.
		var current_door = GameData.DOORS[visitor_node.current_floor]
		# 목적지를 문으로 설정하고 걷기 시작하게 합니다 (to_door 변수값에 true 전달).
		visitor_node.walk_to(current_door, true)
	else:
		# 70% 확률로 그냥 지금 있는 층의 다른 책상을 관람합니다.
		_assign_new_target(visitor_node)

# 관객이 자기 층 문으로 들어가 투명해졌을 때 작동하는 함수
func _on_visitor_reached_door(visitor_node):
	# 1. 이동 가능한 층 목록에서 현재 내가 서 있던 층만 쏙 뺍니다.
	var available_floors = [1, 2, 3]
	available_floors.erase(visitor_node.current_floor)
	
	# 2. 남은 다른 층들 중 갈 곳을 무작위로 추첨합니다. (예: 2층에 있었으면 1층이나 3층 중 하나)
	var new_floor = available_floors.pick_random()
	
	# 3. 관객의 층수 데이터를 새 층으로 변경하고, 좌표도 해당 층의 문 위치로 순간이동 시킵니다.
	visitor_node.current_floor = new_floor
	visitor_node.global_position = GameData.DOORS[new_floor]
	
	# 4. 새 층의 문에서 스르륵 나타나는 페이드 인 효과를 재생합니다.
	visitor_node.fade_in()
	
	# 5. 새 층의 전시대 목적지를 정해주고 다시 걷기 명령을 내립니다.
	_assign_new_target(visitor_node)
