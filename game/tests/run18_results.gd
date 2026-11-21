extends "res://tests/m3_runner.gd"
## Keep the result summary without overwriting the original M3 evidence.

func report(_path: String, data) -> void:
	var owner: String = data.owner_id
	print("BRANCH ", JSON.stringify({
		"policy": data.policy, "owner": owner, "seed": data.input_seed,
		"phase": data.phase, "T": data.T, "P": data.P,
		"team": data.summer.team, "personal": data.summer.personal[owner],
		"ending": data.ending, "ending_read": data.ending_read,
		"commands": data.command_count
	}))
