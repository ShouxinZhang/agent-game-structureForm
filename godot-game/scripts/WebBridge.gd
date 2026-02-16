## WebBridge - Autoload 单例
## 负责 Godot ↔ Next.js (父页面) 的双向通信
## 通过 JavaScript 的 window.postMessage / window.addEventListener 桥接
extends Node

signal player_state_updated(state: Dictionary)
signal battle_result_received(result: Dictionary)
signal game_reset

## 当前玩家状态缓存（从 Next.js 同步过来）
var player_state: Dictionary = {}
## 关卡解锁状态
var quest_states: Array = []
## 是否已连接到父页面
var connected: bool = false

func _ready() -> void:
	if OS.has_feature("web"):
		_setup_js_bridge()
		# 启动后立即请求同步状态
		call_deferred("request_state_sync")
	else:
		# 非 Web 环境：使用本地模拟数据
		_load_mock_state()


func _setup_js_bridge() -> void:
	# 注入 JS 监听器，接收父页面消息
	JavaScriptBridge.eval("""
		window.addEventListener('message', function(event) {
			if (event.data && event.data.type) {
				// 将消息转发到 Godot
				window._godotMessageQueue = window._godotMessageQueue || [];
				window._godotMessageQueue.push(event.data);
			}
		});
		window._godotMessageQueue = [];
		window._godotReady = true;
		// 通知父页面 Godot 已就绪
		window.parent.postMessage({ type: 'godot_ready' }, '*');
	""")
	connected = true


func _process(_delta: float) -> void:
	if not OS.has_feature("web"):
		return
	# 轮询 JS 消息队列
	var queue_len = JavaScriptBridge.eval("window._godotMessageQueue ? window._godotMessageQueue.length : 0")
	if queue_len == null or queue_len == 0:
		return
	for i in range(queue_len):
		var msg_json = JavaScriptBridge.eval(
			"JSON.stringify(window._godotMessageQueue.shift())"
		)
		if msg_json:
			var json = JSON.new()
			var err = json.parse(msg_json)
			if err == OK:
				_handle_message(json.data)


func _handle_message(msg: Dictionary) -> void:
	match msg.get("type", ""):
		"state_sync":
			player_state = msg.get("player", {})
			quest_states = msg.get("quests", [])
			player_state_updated.emit(player_state)
		"battle_result":
			battle_result_received.emit(msg.get("result", {}))
		"reset":
			game_reset.emit()
		"load_level":
			var level_id = msg.get("levelId", 1)
			get_tree().call_group("main_controller", "load_level", level_id)


## 请求父页面同步当前状态
func request_state_sync() -> void:
	_post_to_parent({"type": "request_state"})


## 通知父页面：玩家触发了战斗
func trigger_fight(quest_id: int) -> void:
	_post_to_parent({
		"type": "trigger_fight",
		"questId": quest_id
	})


## 通知父页面：玩家进入了新关卡
func enter_level(level_id: int) -> void:
	_post_to_parent({
		"type": "enter_level",
		"levelId": level_id
	})


## 通知父页面：玩家与 NPC/物品交互
func interact(target: String, data: Dictionary = {}) -> void:
	var payload = {"type": "interact", "target": target}
	payload.merge(data)
	_post_to_parent(payload)


func _post_to_parent(data: Dictionary) -> void:
	if OS.has_feature("web"):
		var json_str = JSON.stringify(data)
		JavaScriptBridge.eval(
			"window.parent.postMessage(%s, '*');" % json_str
		)


## 非 Web 环境模拟数据
func _load_mock_state() -> void:
	player_state = {
		"name": "林玄",
		"level": 1,
		"exp": 0,
		"maxHp": 120,
		"attack": 24,
		"defense": 10,
		"gold": 0,
		"cheatEnabled": true
	}
	quest_states = [
		{"id": 1, "status": "available"},
		{"id": 2, "status": "locked"},
		{"id": 3, "status": "locked"},
		{"id": 4, "status": "locked"},
		{"id": 5, "status": "locked"},
	]
	player_state_updated.emit(player_state)
