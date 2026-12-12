/// @description Init Menu
#region Main

with (new OptionsMenu_Submenu("main", "OPTIONS")) {
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("LEAVE", undefined));
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("CONTROLS", "controls"));
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("DISPLAY", "display"));
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("AUDIO", "audio"));
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("OTHER", "misc"));
	
	self.initialize_list(true);
	other.menu.add_submenu(self);
}

#endregion

#region Controls

with (new OptionsMenu_Submenu("controls", "CONTROLS")) {
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("BACK", "main"));
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("BINDINGS (KEYBOARD)", "bind_keyboard"));
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("BINDINGS (GAMEPAD)", "bind_gamepad"));
	self.add_item(new OptionsMenu_Item_InputGraphics());
	self.add_item(new OptionsMenu_Item_Toggle("downJumpSlide", "DOWN+JUMP", false, ["NONE", "SLIDE"]));
	self.add_item(new OptionsMenu_Item_Toggle("autoFire", "AUTO FIRE"));
	self.add_item(new OptionsMenu_Item_Toggle("chargeToggle", "CHARGE TOGGLE"));
	
	self.initialize_list(true);
	other.menu.add_submenu(self);
}

#endregion

#region Bindings

var i = 0; repeat(2) {
	var _isKeyboard = !(i & 1),
		_submenuID = string("bind_{0}", _isKeyboard ? "keyboard" : "gamepad"),
		_submenuHeader = string("BINDINGS ({0})", _isKeyboard ? "KEYBOARD" : "GAMEPAD");
	
	with (new OptionsMenu_Submenu(_submenuID, _submenuHeader)) {
		self.add_item(new OptionsMenu_Item_SwitchSubmenu("BACK", "controls"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.LEFT, _isKeyboard, "key_left", "LEFT"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.RIGHT, _isKeyboard, "key_right", "RIGHT"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.UP, _isKeyboard, "key_up", "UP"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.DOWN, _isKeyboard, "key_down", "DOWN"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.JUMP, _isKeyboard, "key_jump", "JUMP"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.SHOOT, _isKeyboard, "key_shoot", "SHOOT"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.SLIDE, _isKeyboard, "key_slide", "SLIDE"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.WEAPON_SWITCH_LEFT, _isKeyboard, "key_wpnleft", "WPN. SWITCH (LEFT)"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.WEAPON_SWITCH_RIGHT, _isKeyboard, "key_wpnright", "WPN. SWITCH (RIGHT)"));
		self.add_item(new OptionsMenu_Item_ControlBinding(InputActions.PAUSE, _isKeyboard, "key_pause", "PAUSE"));
		
		self.initialize_list(true);
		other.menu.add_submenu(self);
	}
	i++;
}

#endregion

#region Display

with (new OptionsMenu_Submenu("display", "DISPLAY")) {
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("BACK", "main"));
	self.add_item(new OptionsMenu_Item_Toggle("fullscreen", "FULLSCREEN", true));
	if (!is_browser())
		self.add_item(new OptionsMenu_Item_ScreenSize());
    self.add_item(new OptionsMenu_Item_Toggle("pixelPerfect", "PIXEL PERFECT", true));
    self.add_item(new OptionsMenu_Item_Toggle("vsync", "VSYNC", true));
    self.add_item(new OptionsMenu_Item_Toggle("showFPS", "SHOW FPS"));
    
    self.initialize_list(true);
	other.menu.add_submenu(self);
}

#endregion

#region Audio

with (new OptionsMenu_Submenu("audio", "AUDIO")) {
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("BACK", "main"));
	self.add_item(new OptionsMenu_Item_Slider("volumeMaster", "MASTER VOLUME"));
	self.add_item(new OptionsMenu_Item_Slider("volumeMusic", "MUSIC VOLUME"));
	self.add_item(new OptionsMenu_Item_Slider("volumeSound", "SOUND VOLUME"));
	
	self.initialize_list(true);
	other.menu.add_submenu(self);
}

#endregion

#region Other

with (new OptionsMenu_Submenu("misc", "OTHER")) {
	self.add_item(new OptionsMenu_Item_SwitchSubmenu("BACK", "main"));
	self.add_item(new OptionsMenu_Item_GameSpeed());
	self.add_item(new OptionsMenu_Item_Toggle("horizontalBar", "HEALTHBAR", false, ["VERTICAL", "HORIZONTAL"]));
	self.add_item(new OptionsMenu_Item_Toggle("instantHealthFill", "HEALTH FILL", false, ["GRADUAL", "INSTANT"]));
	self.add_item(new OptionsMenu_Item_Toggle("damagePopup", "DAMAGE POPUP"));
	self.add_item(new OptionsMenu_Item_Toggle("screenShake", "SCREEN SHAKES"));
	
	self.initialize_list(true);
	other.menu.add_submenu(self);
}

#endregion

with (menu) {
	for (var i = 0; i < submenuCount; i++) {
		with (submenus[i]) {
			self.refresh_item_values();
			defaultItem = items[0];
		}
	}
	
	defaultSubmenu = submenus[0];
	self.pass_submenu_focus(defaultSubmenu);
}