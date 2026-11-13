extends RefCounted
## Normalize integral float/int values and preserve fractional IEEE-754 bits.
## Shared by save serialization and simulation evidence hashes.
static func pack(value):
	if value is float:
		if not is_finite(value): return null
		if value == floor(value) and absf(value) < 9007199254740992.0: return int(value)
		var bytes := PackedByteArray()
		bytes.resize(8)
		bytes.encode_double(0,value)
		return {"$f64":bytes.hex_encode()}
	if value is Dictionary:
		var result := {}
		for key in value: result[key] = pack(value[key])
		return result
	if value is Array: return value.map(pack)
	return value

static func encode(value) -> String:
	return JSON.stringify(pack(value),"",true,true)
