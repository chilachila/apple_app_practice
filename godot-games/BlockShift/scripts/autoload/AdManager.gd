extends Node
## Ad manager stub that simulates ad behavior without a real SDK.
## Replace with real ad SDK (AdMob, AppLovin, etc.) in production.

signal ad_completed
signal ad_skipped
signal ad_failed(reason: String)

var _is_showing: bool = false
var _stub_delay: float = 2.0


func show_interstitial() -> void:
	if _is_showing:
		return
	_is_showing = true
	print("AdManager: [STUB] Showing interstitial ad...")
	await get_tree().create_timer(_stub_delay).timeout
	_is_showing = false
	print("AdManager: [STUB] Interstitial ad completed")
	ad_completed.emit()


func show_rewarded(reward_type: String = "hint") -> void:
	if _is_showing:
		return
	_is_showing = true
	print("AdManager: [STUB] Showing rewarded ad for '%s'..." % reward_type)
	await get_tree().create_timer(_stub_delay).timeout
	_is_showing = false
	print("AdManager: [STUB] Rewarded ad completed, reward: %s" % reward_type)
	ad_completed.emit()


func is_ad_available() -> bool:
	return true  # Stub always has ads available


func is_showing() -> bool:
	return _is_showing
