class_name AvatarRig
extends RefCounted
## Esqueleto 2D do avatar (quadro 64×104, pés em y = 101). Calcula marcos anatômicos
## por gênero (≈ 8 cabeças) e as juntas dos braços para cada postura de vitória.
## Roupas e cabelos leem estes marcos — por isso toda opção se adapta aos 3 corpos.

const FRAME_W: int = 64
const FRAME_H: int = 104
const SOLE_Y: int = 101

var gender: int = 0
var pose: int = 0
var cx: float = 32.0
var hh: float = 11.0
var top: float = 13.0
var head_cy: float = 18.0
var head_rx: float = 4.5
var head_ry: float = 5.5
var eye_y: int = 18
var eye_shift: int = 0
var chin: float = 24.0
var neck: float = 2.0
var shoulder_y: float = 28.0
var chest_y: float = 35.0
var waist_y: float = 46.0
var hip_y: float = 52.0
var crotch_y: float = 57.0
var knee_y: float = 79.0
var ankle_y: float = 97.0
var shoulder: float = 10.0
var chest: float = 9.0
var waist: float = 7.0
var hip: float = 7.5
var limb_r: float = 1.5
var bust: bool = false
## arms[0] = braço à esquerda da tela, arms[1] = à direita: {shoulder, elbow, hand}.
var arms: Array[Dictionary] = []


static func build(p_gender: int, p_pose: int) -> AvatarRig:
	var r := AvatarRig.new()
	var b: Dictionary = AvatarOptions.BODIES[clampi(p_gender, 0, 2)]
	r.gender = p_gender
	r.pose = p_pose
	var height := float(b["height"])
	r.hh = height / 8.0
	r.top = SOLE_Y - height
	var bow := 1.0 if p_pose == 3 else 0.0
	r.head_rx = float(b["head_rx"])
	r.head_ry = r.hh * 0.5
	r.head_cy = r.top + r.head_ry + bow
	r.eye_y = int(round(r.head_cy + 0.6))
	r.eye_shift = 1 if p_pose == 2 else 0
	r.chin = r.top + r.hh + bow
	r.neck = float(b["neck"])
	r.shoulder_y = r.top + r.hh * 1.32
	r.chest_y = r.top + r.hh * 2.0
	r.waist_y = r.top + r.hh * 3.0
	r.hip_y = r.top + r.hh * 3.6
	r.crotch_y = r.top + r.hh * 4.05
	r.knee_y = r.top + r.hh * 6.0
	r.ankle_y = r.top + r.hh * 7.7
	r.shoulder = float(b["shoulder"])
	r.chest = float(b["chest"])
	r.waist = float(b["waist"])
	r.hip = float(b["hip"])
	r.limb_r = float(b["limb"])
	r.bust = int(b["bust"]) == 1
	r._build_arms()
	return r


## Meia-largura do tronco na linha y (ombro → peito → cintura → quadril).
func torso_half(y: float) -> float:
	if y < shoulder_y + 1.0:
		return shoulder - 1.6
	if y < chest_y:
		return lerpf(shoulder, chest, (y - shoulder_y) / (chest_y - shoulder_y))
	if y < waist_y:
		return lerpf(chest, waist, (y - chest_y) / (waist_y - chest_y))
	if y < hip_y:
		return lerpf(waist, hip, (y - waist_y) / (hip_y - waist_y))
	return hip


## Centro e meia-largura de cada perna na linha y: [centro_esq, centro_dir, meia].
func leg_at(y: float) -> Array[float]:
	var t := clampf((y - crotch_y) / (ankle_y - crotch_y), 0.0, 1.0)
	var spread := lerpf(hip * 0.5, hip * 0.46, t)
	var half := lerpf(hip * 0.5, limb_r + 0.4, t) if t < 0.55 else lerpf(limb_r + 1.0, limb_r + 0.3, (t - 0.55) / 0.45)
	var out: Array[float] = [cx - spread, cx + spread, half]
	return out


func _build_arms() -> void:
	var ua := hh * 1.45
	var fa := hh * 1.25
	arms.clear()
	for i: int in 2:
		var s := -1.0 if i == 0 else 1.0
		var sh := Vector2(cx + s * (shoulder - 1.2), shoulder_y + 1.5)
		var el := sh + Vector2(s * 1.5, ua)
		var hd := el + Vector2(s * 0.5, fa)
		match pose:
			0:  # Espada cravada: as duas mãos no punho à frente da cintura.
				el = Vector2(cx + s * (shoulder + 0.5), chest_y + 4.0)
				hd = Vector2(cx + s * 0.8, waist_y + 1.5)
			1:  # Mão erguida ao céu (braço à esquerda da tela).
				if i == 0:
					el = sh + Vector2(-2.5, -ua * 0.7)
					hd = el + Vector2(1.2, -fa * 0.85)
			2:  # Olhar sobre o ombro: mão no quadril à direita.
				if i == 1:
					el = sh + Vector2(4.5, ua * 0.75)
					hd = Vector2(cx + waist + 1.2, waist_y + 1.0)
			3:  # Reverência: punho na palma diante do peito.
				el = Vector2(cx + s * (shoulder + 1.0), chest_y + 5.0)
				hd = Vector2(cx + s * 1.0, chest_y + 3.0)
		arms.append({"shoulder": sh, "elbow": el, "hand": hd})
