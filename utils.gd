@icon("res://Sprites/Icons/icon_gear.png")
extends Node
class_name Utilities

#* SIGNALS

## Connects a signal from one node to a method in another node using strings.
## SignalName can be either a String or a Signal.
func add_signal(from: Node, signalName:Variant, to: Node, signalCall: String) -> void:
	if signalName is Signal:
		signalName = _parse_signal_name(signalName)
	if from.has_signal(signalName):
		from.connect(signalName, Callable(to, signalCall))
		#print("Connected Signal from:", from," signalName:", signalName," signalCall:",signalCall, " to:", to)
	else:
		push_warning("Signal '%s' does not exist on %s" % [signalName, from.name])

## Connects multiple signals from one node to methods in another node using a dictionary, containing the singnals and their calls in String format.
func add_signals_from_dictionary(from: Node, signals: Dictionary, to: Node) -> void:
	for key in signals.keys():
		var signalCall = str(signals[key])
		var signalName = key
		add_signal(from, signalName, to, signalCall)

## Parses a signal name from a Signal or String to just the name in String format.
func _parse_signal_name(signalName) -> String:
	var s = str(signalName)
	# If the string contains "]", get the part after it
	if "]" in s:
		return s.split("]")[-1]
	# If the string contains "::", get the part after it
	if "::" in s:
		return s.split("::")[-1]
	return s
