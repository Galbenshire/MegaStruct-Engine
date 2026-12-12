/// @func defer(type, function, delay, pause_mask, caller)
/// @desc Defers the given function to run at the given event/sub-event
///
/// @param {int}  type  When this deferred function should run (see the DeferType enum)
/// @param {function<instance,bool?>}  function  The function to run. Continues running if the function returns false.
/// @param {int}  [delay]  Delays the function by this many frames. Defaults to 0, no delay.
/// @param {int}  [pause_mask]  A bitmask detailing which types of pauses to listen for. Defaults to all non-weapon pauses.
/// @param {instance}  [caller]  The instance deferring this action. Defaults to the calling instance.
///
/// @returns {objDefer}  The deferred action
function defer(_type, _func, _delay = 0, _pauseMask = PauseType.GAMEPLAY, _caller = self) {
	var _depth = (instanceof(_caller) == "instance") ? _caller.depth : layer_get_depth(LAYER_SYSTEM);
	with (instance_create_depth(0, 0, _depth, objDefer)) {
		type = _type;
		caller = _caller;
		deferredAction = method(id, _func);
		pauseMask = _pauseMask;
		delay = _delay;
		__placedInEditor = false;
		
		return self;
	}
	return noone; // Failsafe
}

/// @func game_can_step(mask)
/// @desc Checks if the game is currently in a state where Step Events & Entity Ticks should occur
///
/// @param {int}  [mask]  A bitmask that determines which types of "pauses" should be checked for. Defaults to listening for game pauses, section switches, timescale & hitstun.
///
/// @returns {bool}  Whether the game should process Step Events (true) or not (false)
function game_can_step(_mask = PauseType.GAMEPLAY) {
	if (_mask == 0)
		return true;
	
	var _state = PauseType.PAUSEMENU * global.paused;
	_state += PauseType.TIMESCALE * (global.gameTimeScale.integer <= 0);
	_state += PauseType.HITSTUN * (global.hitStunTimer > 0);
	_state += PauseType.SECTION_SWITCH * global.switchingSections;
	return (_state & _mask) == 0;
};

/// @func health_restore_effect()
/// @desc Gets the object responsible for the health/ammo restore effect
///
/// @returns {objHealthRestoreEffect}
function health_restore_effect() {
	return instance_exists(objHealthRestoreEffect)
		? instance_nearest(0, 0, objHealthRestoreEffect)
		: instance_create_layer(0, 0, LAYER_SYSTEM, objHealthRestoreEffect);
}

/// @func hitstun_apply(duration)
/// @desc "Freezes" the game for the specified duration. Suitable for hit stun effects.
///
/// @param {bool}  duration  Duration of the hitstun
function hitstun_apply(_duration) {
	global.hitStunTimer = max(global.hitStunTimer, _duration);
}

/// @func hitstun_clear()
/// @desc Clears the hitstun timer, stopping any hitstun currently active
function hitstun_clear(_duration) {
	global.hitStunTimer = 0;
}

/// @func input_constant_to_value(constant, correction)
/// @desc Converts a gamepad_button constant to a number, as obtained when remapping controller input
///
/// @param {gamepad_button}  constant  Gamepad constant
/// @param {bool}  [correction]  Whether the returned value should be corrected for non-Windows platforms (true, default) or not (false)
///
/// @returns {int}  The converted input button value, or NOT_FOUND (-1) if nothing was found
function input_constant_to_value(_const, _correction = true) {
	var _val = array_get_index(global.inputButtonLookup, _const);
	
	if (_val != NOT_FOUND && _correction) {
		switch (os_type) {
			case os_gxgames: _val = global.inputButtonConversionGX[_val]; break;
			case os_linux: _val = global.inputButtonConversionUbuntu[_val]; break;
		}
	}
	
	return _val;
}

/// @func input_value_correction(value)
/// @desc Corrects the given gamepad button value for non-Windows platforms
///
/// @param {int}  value  Gamepad button value
///
/// @returns {int}  The corrected button value
function input_value_correction(_val) {
	switch (os_type) {
		case os_gxgames: return array_get_index(global.inputButtonConversionGX, _val);
		case os_linux: return array_get_index(global.inputButtonConversionUbuntu, _val);
		default: return _val;
	}
}

/// @func input_value_to_constant(value)
/// @desc Converts a button number, as obtained when remapping controller input, to a gamepad constant (e.g. gp_face1)
///
/// @param {int}  value  Gamepad button value
///
/// @returns {gamepad_button}  The converted input button value, or NOT_FOUND (-1) if nothing was found
function input_value_to_constant(_val) {
	return array_at(global.inputButtonLookup, input_value_correction(_val)) ?? NOT_FOUND;
}

/// @func is_screen_fading()
/// @desc Checks if there is currently a screen fade in progress
///
/// @returns {bool} 
function is_screen_fading() {
	return instance_exists(objScreenFade);
}

/// @func screen_fade(config, caller)
/// @desc Performs a screen fade.
///		  Various actions can be performed at set parts of the fade.
///
/// @param {instance}  [caller]  The instance creating the fade. Defaults to the calling instance.
///
/// @returns {objScreenFade}  The screen fade
function screen_fade(_caller = self) {
	var _screenFade = instance_create_layer(0, 0, LAYER_FADER, objScreenFade);
	_screenFade.owner = _caller;
	return _screenFade;
}

/// @func queue_pause()
/// @desc Queues up a game pause at the beginning of the next game frame
function queue_pause() {
	objSystem.pause.pauseQueue = QUEUED_PAUSE;
}

/// @func queue_unpause()
/// @desc Queues up a game unpause at the beginning of the next game frame
function queue_unpause() {
	objSystem.pause.pauseQueue = QUEUED_UNPAUSE;
}
