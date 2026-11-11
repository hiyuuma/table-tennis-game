extends RefCounted
## 31-bit Park-Miller state stays exactly representable in JSON and Web JS.
const MODULUS := 2147483647

static func create(seed_value: int) -> Dictionary:
	var value := posmod(seed_value, MODULUS - 1) + 1
	return {"algorithm": "park_miller_48271_v1", "seed": value, "state": value, "position": 0}

static func draw(stream: Dictionary) -> float:
	stream.state = (int(stream.state) * 48271) % MODULUS
	stream.position = int(stream.position) + 1
	return float(stream.state) / float(MODULUS)

