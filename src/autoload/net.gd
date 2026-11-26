extends Node
## Session and transport layer (TECH_DESIGN §4, §6).
##
## Gameplay code only talks to this API and never knows which transport
## (ENet for development, Steam for real play) is in use.
## Launch arguments (`--solo`, `--host`, `--join=ADDR`) are read with [CmdArgs].
##
## Bootstrap stub: the transports arrive in prompt 02 (ENet) and prompt 17 (Steam).
## Until then the queries answer for an offline solo session.

@warning_ignore_start("unused_signal") # Emitted once the transports exist (prompt 02).
signal peer_joined(peer: int)
signal peer_left(peer: int)
signal session_started
signal session_ended(reason: String)
@warning_ignore_restore("unused_signal")

const _NOT_YET: String = "Net: not implemented until prompt 02."


## Starts an offline, single-player session.
func start_solo() -> Error:
	push_error(_NOT_YET)
	return ERR_UNAVAILABLE


## Hosts an ENet session (development transport).
@warning_ignore("unused_parameter")
func host_enet(port: int) -> Error:
	push_error(_NOT_YET)
	return ERR_UNAVAILABLE


## Joins an ENet session at [param addr]:[param port].
@warning_ignore("unused_parameter")
func join_enet(addr: String, port: int) -> Error:
	push_error(_NOT_YET)
	return ERR_UNAVAILABLE


## Hosts a Steam lobby (prompt 17).
func host_steam() -> Error:
	push_error("Net: Steam arrives in prompt 17.")
	return ERR_UNAVAILABLE


## Joins a Steam lobby (prompt 17).
@warning_ignore("unused_parameter")
func join_steam(lobby_id: int) -> Error:
	push_error("Net: Steam arrives in prompt 17.")
	return ERR_UNAVAILABLE


## Leaves the current session, if any.
func leave() -> void:
	pass


## True on the host, and in solo.
func is_host() -> bool:
	return multiplayer.is_server()


## This peer's id (1 on the host and in solo).
func local_id() -> int:
	return multiplayer.get_unique_id()


## Every peer in the session, including this one.
func peer_ids() -> PackedInt32Array:
	var ids: PackedInt32Array = PackedInt32Array([local_id()])
	ids.append_array(multiplayer.get_peers())
	return ids


## The info a peer shared when it joined (name, character, upgrades). Empty until prompt 02.
@warning_ignore("unused_parameter")
func get_player_info(peer: int) -> Dictionary:
	return {}
