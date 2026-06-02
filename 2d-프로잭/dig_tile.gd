# dig_tile.gd
extends TextureButton

@export var dirt_textures: Array[Texture2D]

var hp: int = 3             
var is_dug: bool = false
var item_underneath: String = "none"

signal artifact_found(item_name)

func _ready():
	reset_tile()
	pressed.connect(_on_tile_clicked)

func _on_tile_clicked():
	if is_dug:
		return
		
	if GameData.dig_tickets <= 0:
		print("발굴권이 부족합니다!")
		return
		
	GameData.use_ticket()
	hp -= 1
	
	if hp == 2:
		texture_normal = dirt_textures[1]
	elif hp == 1:
		texture_normal = dirt_textures[2]
	elif hp == 0:
		is_dug = true
		
		# ──────────────── [수정된 핵심 부분] ────────────────
		# visible = false 대신, 투명도(modulate)를 0으로 만들고 클릭을 차단(disabled)합니다.
		# 이렇게 하면 바둑판 대열은 그대로 유지되면서 흙만 투명하게 사라집니다!
		modulate.a = 0.0  # 완전히 투명하게 설정
		disabled = true   # 클릭 안 되게 막음
		# ──────────────────────────────────────────────────
		
		reveal_item()

func reveal_item():
	if item_underneath != "none":
		artifact_found.emit(item_underneath)

# 보드판 리셋 시 초기화
func reset_tile():
	hp = 3
	is_dug = false
	
	# ──────────────── [초기화 시 원상복구] ────────────────
	modulate.a = 1.0  # 다시 원래대로 보이게 함
	disabled = false  # 다시 클릭할 수 있게 활성화
	# ──────────────────────────────────────────────────
	
	item_underneath = "none"
	if dirt_textures.size() > 0:
		texture_normal = dirt_textures[0]
