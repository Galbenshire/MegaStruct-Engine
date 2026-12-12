if (--errorTimer == 0)
    errorMessage = "";

var _key = undefined,
    _skip = keyboard_check_pressed(vk_delete),
    _isDone = false;

if (isBindingKeyboard) {
    if (keyboard_check_pressed(vk_anykey) && !_skip) {
        _key = keyboard_key;
        if (array_contains(illegalKeys, _key))
            errorMessage = "INVALID KEY";
        
        if (errorMessage != "") {
            errorTimer = 60;
            play_sfx(sfxError);
            exit;
        }
    }
} else {
    var i = 0; repeat(gamepad_button_count(controllerID)) {
        if (gamepad_button_check_pressed(controllerID, i)) {
            _key = i;
            break;
        }
        i++;
    }
}

if (_skip) {
    play_sfx(sfxMenuMove);
    _isDone = true
} else if (!is_undefined(_key)) {
    if (isBindingKeyboard)
        options_data().assign_input_key(inputBind, _key);
    else
        options_data().assign_input_button(inputBind, _key);
    
    play_sfx(sfxMenuSelect);
    _isDone = true;
}

if (_isDone)
    instance_destroy();