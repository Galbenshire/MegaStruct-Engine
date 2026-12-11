/// @description Method Init
/// @init
    
    /// -- set_depth_offset(offset)
	/// Offsets the fade from the FADER layer
	///
	/// @param {int}  offset  How much to offset by
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_depth_offset(_offset) {
        depth += _offset;
        return self;
    }
    
    /// -- set_fade_timings(fade_out, fade_hold, fade_in)
	/// Configures the timings of the fade
	///
	/// @param {int}  fade_out  Duration of the fade out
	/// @param {int}  fade_hold  How long to hold after fading out
	/// @param {int}  fade_in  Duration of the fade in
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_fade_timings(_fadeOut, _fadeHold, _fadeIn) {
        fadeOutDuration = _fadeOut;
        fadeHoldDuration = _fadeHold;
        fadeInDuration = _fadeIn;
        return self;
    }
    
    /// -- set_fade_type(type)
	/// Configures the type of fade this is, which will determine which blend modes to use
	/// Note: This will also change the colour used for the fade
	///
	/// @param {int}  type  Type of fade (see the `ScreenFadeType` enum)
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_fade_type(_type) {
		fadeType = _type;
		
		switch (fadeType) {
			case ScreenFadeType.ADD: fadeColour = c_white; break;
			case ScreenFadeType.SUBTRACT: fadeColour = c_white; break;
			default: fadeColour = c_black; break;
		}
		
		return self;
    }
    
    /// -- set_multiple_params(params)
	/// Edits multiple variables on this screen fade at once
	///
	/// @param {struct}  params  A struct of each variable to edit
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_multiple_params(_params) {
		struct_foreach(_params, function(_name, _value) /*=>*/ { variable_instance_set(id, _name, _value); });
		return self;
    }
    
    /// -- set_on_fade_in_start(func)
	/// Sets the callback for when the fade in begins
	///
	/// @param {function<instance,void>}  func  The callback to run. fn(owner)
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_on_fade_in_start(_func) {
        onFadeInStart = method(id, _func);
        return self;
    }
    
    /// -- set_on_fade_in_end(func)
	/// Sets the callback for when the fade in ends
	///
	/// @param {function<instance,void>}  func  The callback to run. fn(owner)
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_on_fade_in_end(_func) {
        onFadeInEnd = method(id, _func);
        return self;
    }
    
    /// -- set_on_fade_out_start(func)
	/// Sets the callback for when the fade out begins
	///
	/// @param {function<instance,void>}  func  The callback to run. fn(owner)
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_on_fade_out_start(_func) {
        onFadeOutStart = method(id, _func);
        return self;
    }
    
    /// -- set_on_fade_out_end(func)
	/// Sets the callback for when the fade out ends
	///
	/// @param {function<instance,void>}  func  The callback to run. fn(owner)
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_on_fade_out_end(_func) {
        onFadeOutEnd = method(id, _func);
        return self;
    }
    
    /// -- set_param(var_name, value)
	/// Sets a value of a specified variable on this screen fade
	///
	/// @param {string}  var_name  The name of the variable to set
	/// @param {any}  value  The value to set the variable to
	///
	/// @returns {objScreenFade}  The screen fade itself. Useful for method chaining.
    function set_param(_name, _value) {
        variable_instance_set(id, _name, _value);
        return self;
    }