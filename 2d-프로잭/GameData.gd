# ==========================================
# GameData.gd (최종 수정본)
# ==========================================
extends Node

var current_gold: int = 0         # 현재 돈
var dig_tickets: int = 6          # 남은 발굴권 (기본 6개 지급)
var unlocked_artifacts: Array = [] # 획득한 유물 보관함 (이제 빈 상태로 시작합니다)

# 인지도 및 관객 변수
var current_popularity: int = 0   # 현재 누적된 총 인지도
var current_visitors: int = 0     # 현재 박물관에 입장할 수 있는 관객 수

signal gold_changed(new_gold)
signal tickets_changed(new_tickets)
signal artifact_unlocked(artifact_name)
signal placed_artifacts_changed   # 전시 상태가 변경되었을 때 발생할 신호

# 인지도 및 관객 관련 신호
signal popularity_changed(new_popularity)
signal visitors_changed(new_visitors)

# 1. 유물 데이터베이스
const ARTIFACT_DB = {
	"빗살무늬토기 깊은바리": {
		"texture_path": "res://Asset/ChatGPT Image 2026년 6월 2일 오전 07_32_28 (2).png",
		"popularity_per_sec": 3,  # 전시 시 초당 인지도 3씩 누적 증가
		"description": """김천 율곡유적 제7호 주거지에서 출토된 신석기시대 빗살무늬토기 깊은바리이다. 
		전체적인 기형은 바닥부분이 둥근 모양으로 토기 가운데를 기준으로 하부 바닥쪽으로는 문양이 없고, 상부 입술부분으로 가면서는 빗살무늬를 새겼다."""
	},
	"비파형동검": {
		"texture_path": "res://Asset/ChatGPT Image 2026년 6월 2일 오전 07_32_28 (1).png", # 경로를 실제 이름으로 수정해 주세요
		"popularity_per_sec": 3,  # 전시 시 초당 인지도 1씩 누적 증가
		"description":"""청동기시대. 청동기시대에 들어오면서 식량의 생산과 무기 등을 사용하는 시기에서 구리와 주석 그리고 몇몇 물질을 합쳐서 청동이라는 합금을 만들었다. 
		또한 율목리 유적 동쪽 기슭에 4호 집자리 입구에서 열에 눌린 숯들과 비파형동검을 공간의 비파형 동검의 일부분만 발견하였다.
		이 비파형동검은 청동시대의 상징과 권위를 보여주는 유물로 추정되며 권위와 출중한 지식과 관련된 집단의 의례용으로 사용했던 것으로 추정된다. 
		뒷날 비파와 언뜻 모양이 비슷하다는 점에서 제조법이 매우 돕다."""
	},
	"청자 상감 여지 국화무늬 대접": {
		"texture_path": "res://Asset/ChatGPT Image 2026년 6월 2일 오전 07_30_56.png",
		"popularity_per_sec": 3,  # 전시 시 초당 인지도 1씩 누적 증가
		"description":"""고려시대. 청자 대접으로 바깥쪽 면에는 풍요로운 삶을 상징하는 모란꽃과 넝쿨무늬를, 안쪽 면에는 넝쿨무늬와 여지무늬를 흑백 상감하였다.
		여지(荔枝)는 중국 남부지역이 원산지인 열대과일로 고려시대 관리나 왕세자의 허리띠를 장식했던 문양이기도 하다."""
	}
}

# 현재 전시 공간 상태 (Key: 전시대 이름, Value: 전시된 유물 이름)
var placed_artifacts: Dictionary = {}

# [수정] 강제 해금되던 _ready() 함수 부분을 완전히 삭제했습니다.

func add_gold(amount: int):
	current_gold += amount
	gold_changed.emit(current_gold)

# 발굴권 구매 함수
func buy_tickets() -> bool:
	if current_gold >= 200:
		current_gold -= 200
		gold_changed.emit(current_gold)
		
		dig_tickets += 10
		tickets_changed.emit(dig_tickets)
		return true
	return false

# 발굴권 1개 소모 함수
func use_ticket() -> bool:
	if dig_tickets > 0:
		dig_tickets -= 1
		tickets_changed.emit(dig_tickets)
		return true
	return false

# 유물 획득 처리 함수
func unlock_artifact(art_name: String):
	if not unlocked_artifacts.has(art_name):
		unlocked_artifacts.append(art_name)
		artifact_unlocked.emit(art_name)

# 유물을 전시대에 배치하는 함수
func place_artifact(stand_id: String, art_name: String) -> void:
	placed_artifacts[stand_id] = art_name
	placed_artifacts_changed.emit()

# 유물을 전시대에서 회수하는 함수
func remove_artifact(stand_id: String) -> void:
	if placed_artifacts.has(stand_id):
		placed_artifacts.erase(stand_id)
		placed_artifacts_changed.emit()

# ──────────────── [초당 1번씩 호출될 실시간 인지도 누적 로직] ────────────────
func generate_passive_popularity() -> void:
	var pop_to_add = 0
	
	# 현재 전시 중인 모든 유물의 초당 인지도 값을 더합니다.
	for stand in placed_artifacts:
		var art_name = placed_artifacts[stand]
		var art_info = ARTIFACT_DB.get(art_name)
		if art_info and art_info.has("popularity_per_sec"):
			pop_to_add += art_info["popularity_per_sec"]
			
	# 전시된 유물이 있다면 인지도 누적 시작
	if pop_to_add > 0:
		current_popularity += pop_to_add
		popularity_changed.emit(current_popularity)
		
		# 인지도 10당 관객 1명 공식 적용
		var new_visitors = current_popularity / 10
		if new_visitors != current_visitors:
			current_visitors = new_visitors
			visitors_changed.emit(current_visitors)
			
		# 현재 박물관에 입장해 배회 중인 관객 수에 비례하여 1명당 50원씩 초당 지급합니다.
		if current_visitors > 0:
			var visitor_income = current_visitors * 50
			add_gold(visitor_income) # 전역 금고에 돈 추가 및 UI 자동 갱신
		# 
		print("초당 증가 인지도: +", pop_to_add, " | 총 인지도: ", current_popularity, " | 관객 수: ", current_visitors, "명")

# ──────────────── [층별 바닥 높이 및 문 좌표 추가] ────────────────
# 화면의 층별 바닥
const FLOOR_Y = {
	1: 600, # 1층 바닥 높이
	2: 410, # 2층 바닥 높이
	3: 232  # 3층 바닥 높이
}

# 관객이 소환되거나 들어갈 각 층별 우측 문의 좌표입니다.
const DOORS = {
	1: Vector2(1080, 600),
	2: Vector2(1080, 410),
	3: Vector2(1080, 232)
}
