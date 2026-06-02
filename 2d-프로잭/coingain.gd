# coingain.gd
extends Label

func _ready():
	scale = Vector2(2,2) # <-- 등장할 때 크기를 1.5배로 설정
	# 텍스트의 정렬 기준을 중앙으로 설정 (선택 사항)
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Godot 4의 아주 강력한 애니메이션 도구인 'Tween'을 생성합니다.
	var tween = create_tween()
	
	# 이동과 투명화를 동시에 실행하도록 설정
	tween.set_parallel(true)
	
	# 1. 0.8초 동안 Y축으로 -60픽셀만큼 위로 이동
	tween.tween_property(self, "position:y", position.y - 60, 0.8)
	
	# 2. 0.8초 동안 서서히 투명해짐 (Modulate의 알파값을 0으로)
	tween.tween_property(self, "modulate:a", 0.0, 0.8)
	
	# 3. 애니메이션이 전부 끝나면 이 텍스트 노드를 메모리에서 자동 삭제
	tween.chain().tween_callback(queue_free)
