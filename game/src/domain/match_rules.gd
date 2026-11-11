extends RefCounted

static func server(match_state: Dictionary, rules: Dictionary) -> int:
	var total := int(match_state.points[0]) + int(match_state.points[1])
	var switches := int(total / int(rules.service_interval))
	if total >= int(rules.deuce_at) * 2:
		switches = int(rules.deuce_at) + total - int(rules.deuce_at) * 2
	return (int(match_state.first_server) + match_state.completed_games.size() + switches) % 2

static func award(match_state: Dictionary, winner: int, rules: Dictionary) -> bool:
	match_state.points[winner] = int(match_state.points[winner]) + 1
	var a := int(match_state.points[0])
	var b := int(match_state.points[1])
	if maxi(a, b) < int(rules.points_to_win) or absi(a - b) < int(rules.win_margin):
		return false
	match_state.games[winner] = int(match_state.games[winner]) + 1
	match_state.completed_games.append(match_state.points.duplicate())
	if int(match_state.games[winner]) >= int(rules.games_to_win):
		match_state.phase = "finished"
		match_state.winner = winner
	else:
		match_state.points = [0, 0]
	return true

