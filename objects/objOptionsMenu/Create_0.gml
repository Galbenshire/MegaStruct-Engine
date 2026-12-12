menu = new OptionsMenu();
guiTemplate = new GUITemplate(pfbOptionsMenu);
guiPositionHeader = guiTemplate.get_position("header");
guiPositionBody = guiTemplate.get_position("body");

phase = 0;
phaseTimer = 0;

crossFadeDuration = 10;

bgY = 0;
bgSpeed = 1/5;
fgAlpha = 0;

var _controlsStr = $"<B|{InputActions.UP}>NAV.  "
    + $"<B|{InputActions.JUMP}>CONFIRM  "
    + $"<B|{InputActions.SHOOT}>BACK";
controlsPosition = guiTemplate.get_position("controls");
controlsText = create_richtext(_controlsStr)
	.set_align(fa_center, fa_middle)
	.rebuild_text();
	
dPadChar = controlsText.get_character(0);
dPadTimer = 0;
dPadSequence = [InputActions.UP, InputActions.RIGHT, InputActions.DOWN, InputActions.LEFT];
dPadSequenceIndex = 0;

event_user(0); // Menu Init

appSurfResizeListener = signal_bus().connect_to_signal(SIGNAL_APPSURF_RESIZE, self, function(_data) /*=>*/ { menu.get_submenu("display").refresh_item_values(); });