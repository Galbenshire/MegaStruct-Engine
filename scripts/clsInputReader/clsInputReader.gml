/// @func InputReader()
/// @desc A struct designed to read input from the player.
///		  Each input action will be check by its corresponding key; the results are then stored.
///		  It also holds reference to the player's gamepad, for gamepad input.
///
///       On each game frame, this struct should be updated to get new input from the player.
///       By default, this is performed by objSystem.
function InputReader() constructor {
	#region Variables
	
	static AXIS_DEADZONE = 0.4;
	
    controller = NO_CONTROLLER; /// @is {number} Controller index to use for this Input Reader (-1 means no controller)
    results = 0; // A bitmask number; each bit represents an input action
    
    #endregion
    
    #region Functions
    
    /// @method has_axis_input(axis, direction)
	/// @desc Checks if the reader's controller has input in the specified axis
	///
	/// @param {gamepad_axis}  axis  The axis to check for
	/// @param {int}  direction  The direction of the axis to check
	///
	/// @returns {bool}  Whether the axis has input (true) or not (false)
    static has_axis_input = function(_axis, _dir) {
		return self.has_controller()
			? gamepad_axis_value(controller, _axis) * _dir > AXIS_DEADZONE
			: false;
    };
    
    /// @method has_controller()
	/// @desc Checks if the reader has an assigned controller
	///
	/// @returns {bool}  Whether the reader has a controller (true) or not (false)
    static has_controller = function() {
		return controller != NO_CONTROLLER;	
    };
    
    /// @method has_controller_input()
	/// @desc Checks if the reader currently has controller input
	///
	/// @returns {bool}  Whether the reader has controller input (true) or not (false)
    static has_controller_input = function() {
		if (!self.has_controller())
			return false;
		
		var i = 0; repeat(gamepad_button_count(controller)) {
			if (gamepad_button_check_pressed(controller, i))
			    return true;
			i++;
		}
		
		return false;
    };
    
    /// @method update()
	/// @desc Updates the reader's results by reading each input action
    static update = function() {
        results = 0;
        for (var i = 0; i < InputActions.COUNT; i++)
            results |= (self.read_input(i) << i);
    };
    
    /// @method read_input(index)
	/// @desc Checks for input from the player for the given input action
	///
	/// @param {int}  index  The input action to check for (see the InputActions enum)
	///
	/// @returns {bool}  Whether the input action has input (true) or not (false)
    static read_input = function(_index) {
        var _optionsData = options_data(),
            _key = _optionsData.keys[_index],
            _button = _optionsData.buttons[_index],
            _input = keyboard_check(_key) && !is_keyboard_used_debug_overlay();
        
		if (self.has_controller()) {
            _input |= gamepad_button_check(controller, _button);
            
            switch (_index) {
                case InputActions.LEFT: _input |= self.has_axis_input(gp_axislh, -1); break;
                case InputActions.RIGHT: _input |= self.has_axis_input(gp_axislh, 1); break;
                case InputActions.UP: _input |= self.has_axis_input(gp_axislv, -1); break;
                case InputActions.DOWN: _input |= self.has_axis_input(gp_axislv, 1); break;
            }
		}
		
		return _input;
    };
    
    #endregion
}