# display_stand.gd
extends TextureButton

# 인스펙터 창에서 이 전시대의 고유 이름을 다르게 부여할 수 있습니다.
@export var stand_id: String = "DisplayStand3"

@onready var artifact_sprite = $ArtifactSprite

# 클릭되었을 때 전시대 ID를 담아 보낼 신호
signal stand_clicked(id: String)

func _ready():
	# 자기 자신(버튼)이 눌리면 실행할 함수 연결
	pressed.connect(_on_pressed)
	
	# 전역 데이터 금고(GameData)의 전시 변경 신호를 감지하여 화면 갱신
	GameData.placed_artifacts_changed.connect(update_display)
	
	# 게임 시작 시 첫 화면 갱신
	update_display()

func _on_pressed():
	# 내가 클릭되었다는 신호를 전시대 ID와 함께 외부로 보냅니다.
	stand_clicked.emit(stand_id)

# 현재 이 전시대에 유물이 배치되어 있다면 이미지를 띄우고, 없으면 숨깁니다.
func update_display():
	if GameData.placed_artifacts.has(stand_id):
		var art_name = GameData.placed_artifacts[stand_id]
		var art_info = GameData.ARTIFACT_DB.get(art_name)
		
		# 유물 정보가 있고 실제 이미지 파일이 존재할 때만 로드
		if art_info and ResourceLoader.exists(art_info.texture_path):
			artifact_sprite.texture = load(art_info.texture_path)
			artifact_sprite.visible = true
		else:
			# 이미지 경로에 파일이 아직 없는 개발 단계에서는 텍스트만 출력되거나 숨김 처리됩니다.
			artifact_sprite.visible = false
	else:
		artifact_sprite.visible = false
