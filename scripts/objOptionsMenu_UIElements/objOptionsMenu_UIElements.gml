#region Menu

function OptionsMenu() : UIFramework_Menu() constructor {
	nextSubmenu = undefined;
    
    /// @method switch_to_submenu(submenu_id, sfx)
    static switch_to_submenu = function(_submenuID, _sfx = selectSFX) {
		nextSubmenu = get_submenu(_submenuID);
		owner.phase = 10;
		owner.phaseTimer = 0;
		play_sfx(_sfx);
    };
    
    /// @method leave_options_menu(sfx)
    static leave_options_menu = function(_sfx = selectSFX) {
		play_sfx(_sfx);
		options_data().save_to_file();
		
		if (room == mnuOptions) {
			go_to_room(mnuTitleScreen);
		} else {
			screen_fade()
				.set_fade_timings(10, 1, 10)
				.set_on_fade_out_end(function(_self) /*=>*/ { instance_destroy(_self.owner); });
		}
    };
}

#endregion

#region Submenu (only one type needed)

function OptionsMenu_Submenu(_id, _header) : UIFramework_Submenu(_id) constructor {
	header = _header;
	
	optionsStartAt = 1;
	optionsMaxVisible = 6;
	optionsMinScrollPoint = 2;
	optionsMaxScrollPoint = 3;
	
	currentItemIndex = 0;
	
	/// @method on_focus_enter()
	static on_focus_enter = function() {
		if (id == "main" && !is_undefined(menu.previousSubmenu))
			defaultItem = previousItem;
	};
	
	/// @method on_tick(inputs)
    static on_tick = function(_inputs) {
		if (menu.isCanceled) {
			var _returnOption = self.get_item("back");
			if (is_undefined(_returnOption.targetSubmenu))
				menu.leave_options_menu(sfxMenuSwitch);
			else
				menu.switch_to_submenu(_returnOption.targetSubmenu, sfxMenuSwitch);
			
			return false;
		}
		
		return true;
    };
	
	/// @method render(x, y)
    static render = function(_x, _y) {
		var _relativeIndex = currentItemIndex - optionsStartAt;
		if (_relativeIndex <= optionsMinScrollPoint) {
			optionsStartAt = max(1, currentItemIndex - optionsMinScrollPoint);
		} else if (_relativeIndex >= optionsMaxScrollPoint) {
			optionsStartAt = min(currentItemIndex - optionsMaxScrollPoint, itemCount - optionsMaxVisible);
			optionsStartAt = max(1, optionsStartAt);
		}
		
		draw_set_valign(fa_top);
		items[0].render(_x, _y);
		_y += 24;
		
		var _visibleOptionCount = min(itemCount - 1, optionsMaxVisible);
		var i = 0; repeat(_visibleOptionCount) {
			var _optionIndex = optionsStartAt + i;
			
			if (i == 0 && _optionIndex > 1)
				draw_sprite(sprInputPromptKeySpecial, 1, _x, _y - 8);
			if (i == optionsMaxVisible - 1 && _optionIndex < itemCount - 1)
				draw_sprite(sprInputPromptKeySpecial, 3, _x, _y + 16);
			
			items[_optionIndex].render(_x, _y);
			_y += 16;
			i++;
		}
    };
    
    /// @method refresh_item_values()
    static refresh_item_values = function() {
		var i = 0; repeat(itemCount) {
			items[i].refresh_value();
			i++;
		}
    };
}

#endregion

#region Items

// The base option item, that the others below inherit from
function OptionsMenu_Item(_id, _label) : UIFramework_Item(_id) constructor {
    label = _label;
    value = "";
    
    /// @method on_focus_enter()
	/// @desc Called when this item gains focus
    static on_focus_enter = function() {
		submenu.currentItemIndex = array_get_index(submenu.items, self);
    };
    
    /// @method render(x, y)
	/// @desc Renders this item
    static render = function(_x, _y) {
		draw_set_colour(is_focused() ? c_yellow : c_white);
		draw_set_halign(fa_left);
		draw_text(_x - 96, _y, label);
		draw_set_halign(fa_right);
		draw_text(_x + 96, _y, value);
    };
    
    /// @method refresh_value()
    static refresh_value = function() {
		//...
    };
}

// Option that allows for control binding
function OptionsMenu_Item_ControlBinding(_input, _isKeyboard, _id, _label) : OptionsMenu_Item(_id, _label) constructor {
	isKeyboard = _isKeyboard;
	inputType = _input;
	
	/// @method on_confirm()
	static on_confirm = function() {
        if (!isKeyboard && !objSystem.input.reader.has_controller()) {
            play_sfx(sfxError);
            return;
        }
        
        instance_create_depth(game_view().center_x(), game_view().center_y(), owner.depth - 1, objControlsRebinder, {
			isBindingKeyboard: isKeyboard,
			bindName: label,
			inputBind: inputType
        });
        owner.phase = 20;
    };
    
    /// @method render(x, y)
	/// @desc Renders this item
    static render = function(_x, _y) {
		draw_set_colour(is_focused() ? c_yellow : c_white);
		draw_set_halign(fa_left);
		draw_text(_x - 96, _y, label);
		draw_input_prompt(_x + 88, _y, inputType, isKeyboard, owner.image_alpha);
    };
}

// Option that tweaks the game speed
function OptionsMenu_Item_GameSpeed() : OptionsMenu_Item("gamespeed", "GAME SPEED") constructor {
	/// @method on_x_dir(dir)
	static on_x_dir = function(_dir) {
		var _newSpeed = (options_data().gameSpeed == 1) ? 50/60 : 1;
        options_data().gameSpeed = _newSpeed;
        refresh_value();
        play_sfx(sfxMenuMove);
	};
	
	/// @method refresh_value()
    static refresh_value = function() {
		value = (options_data().gameSpeed == 1) ? "NTSC" : "PAL";
    };
}

// Input Graphics
function OptionsMenu_Item_InputGraphics() : OptionsMenu_Item("buttonstyle", "BUTTONS") constructor {
	/// @method on_x_dir(dir)
	static on_x_dir = function(_dir) {
		var _newStyle = modf(options_data().buttonStyle + _dir, array_length(global.inputPromptGraphics));
        options_data().buttonStyle = _newStyle;
        self.refresh_value();
        play_sfx(menu.moveSFX);
	};
	
	/// @method refresh_value()
    static refresh_value = function() {
		switch (options_data().buttonStyle) {
			case 0: value = "XBOX"; break;
			case 1: value = "PLAYSTATION"; break;
			case 2: value = "SWITCH"; break;
			default: value = "???"; break;
		}
    };
}

// Screen size option
function OptionsMenu_Item_ScreenSize() : OptionsMenu_Item("screensize", "SCREEN SIZE") constructor {
	/// @method on_x_dir(dir)
	static on_x_dir = function(_dir) {
		with (options_data()) {
            var _prevSize = screenSize;
            self.set_screen_size(screenSize + _dir);
            
            if (screenSize != _prevSize) {
                with (other) {
					self.refresh_value();
					play_sfx(menu.moveSFX);
				}
                game_window().update_screen();
                game_window().center_window();
            }
        }
	};
	
	/// @method refresh_value()
    static refresh_value = function() {
		value = string(options_data().screenSize);
    };
}

// Volume slider options
function OptionsMenu_Item_Slider(_id, _label) : OptionsMenu_Item(_id, _label) constructor {
	/// @method on_x_dir(dir)
	static on_x_dir = function(_dir) {
		var _prevVolume = options_data()[$ id];
		
		switch (id) {
			case "volumeMaster": options_data().change_master_volume(10 * _dir); break;
			case "volumeMusic": options_data().change_music_volume(10 * _dir); break;
			case "volumeSound": options_data().change_sound_volume(10 * _dir); break;
		}
        
        if (options_data()[$ id] != _prevVolume) {
			self.refresh_value();
			play_sfx(sfxMenuMove);
        }
	};
	
	/// @method refresh_value()
    static refresh_value = function() {
		value = floor(options_data()[$ id] * 100);
    };
}

// Options that switch the current submenu (also the option that leaves the Options Menu)
function OptionsMenu_Item_SwitchSubmenu(_label, _submenuID) : OptionsMenu_Item("back", _label) constructor {
	targetSubmenu = _submenuID;
	
	/// @method on_confirm()
	static on_confirm = function() {
		if (is_undefined(targetSubmenu))
			menu.leave_options_menu();
		else
			menu.switch_to_submenu(targetSubmenu);
	};
}

// Options that toggle a value between true & false
function OptionsMenu_Item_Toggle(_id, _label, _updateScreen = false, _toggleValues = ["OFF", "ON"]) : OptionsMenu_Item(_id, _label) constructor {
	toggleValues = _toggleValues;
	updateScreen = _updateScreen;
	
	/// @method on_x_dir(dir)
	static on_x_dir = function(__) {
		var _optionsData = options_data();
		
		_optionsData[$ id] = !_optionsData[$ id];
        refresh_value();
        play_sfx(sfxMenuMove);
        
        if (updateScreen)
			game_window().update_screen();
		
		if (id == "autoFire" || id == "chargeToggle") {
			if (_optionsData.autoFire && !_optionsData.chargeToggle) {
				_optionsData.chargeToggle |= (id == "autoFire");
				_optionsData.autoFire &= ~(id == "chargeToggle");
				submenu.get_item("autoFire").refresh_value();
				submenu.get_item("chargeToggle").refresh_value();
			}
		}
	};
	
	/// @method refresh_value()
	static refresh_value = function() {
		value = toggleValues[bool(options_data()[$ id])];
	};
}

#endregion
