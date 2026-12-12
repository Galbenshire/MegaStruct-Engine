/// === MACROS relating to RichText ===

enum RichTextColourFlag {
	NONE,
	GRADIENT,
	RAINBOW
}

enum RichTextGlyphMod {
	NONE,
	BINARY,
	CAPJITTER,
	PROFANITY
}

enum RichTextMotion {
	IDLE,
	SHAKE,
	WAVE,
	TORNADO,
	TWITCH
}

enum RichTextRebuildLvl {
	NONE,
	POSITION,
	SIZE,
	LINES,
	TEXT,
	MAX
}


/// @func RichText(text)
/// @desc A class designed to render text with a bit more oomph to them.
///
/// @param {string}  text  The text to supply the RichText with
function RichText(_text) constructor {
	#region Static Data
	
	static styler = {
		blend: c_white,
		motion: RichTextMotion.IDLE,
		alignV: fa_middle,
		glyphMod: RichTextGlyphMod.NONE,
		delay: 0,
		tags: ""
	};
	
	static rainbowLookup = [ $5800E4, $0038F8, $00B8F8, $00B800, $D8E800, $F87800, $CC00D8 ];
	static rainbowLookupSize = array_length(rainbowLookup);
	static colourLookup = {
		"aqua": c_aqua,
		"black": c_black,
		"blue": c_blue,
		"dkgray": c_dkgray,
		"dkgrey": c_dkgrey,
		"fuchsia": c_fuchsia,
		"gray": c_gray,
		"grey": c_grey,
		"green": c_green,
		"lime": c_lime,
		"ltgray": c_ltgray,
		"ltgrey": c_ltgrey,
		"maroon": c_maroon,
		"navy": c_navy,
		"olive": c_olive,
		"orange": c_orange,
		"purple": c_purple,
		"red": c_red,
		"silver": c_silver,
		"teal": c_teal,
		"white": c_white,
		"yellow": c_yellow
	};
	static alignLookup = {
		"top": fa_top,
		"middle": fa_middle,
		"bottom": fa_bottom
	};
	
	#endregion
	
    #region Variables
	
	// General
	inputString = _text; /// @is Represents the text as inputted by the user, including all the text effect. This will be processed into the `characters` variable.
	timer = 0; /// @is {int}
	characters = []; /// @is {array<RichTextChar>} An array of each character in this text, and their text effects, if any.
	lines = []; /// @is {array<RichTextLine>} Represents each line of the text label
	visibleCharacters = infinity;
	debugDraw = false;
	
	// Positioning (relative to draw coords)
	x = 0;
	y = 0;
	
	// Stylings
	maxWidth = infinity; /// @is {int} Maximun width of this text area.
	font = draw_get_font();
	alignH = fa_left;
	alignV = fa_top;
	dynamicSize = false;
	lineSpacing = 0;
	letterSpacing = 0;
	textShadow = false;
	defaultColour = c_white;
	
	// Size
	totalWidth = 0; /// @is {int}
	totalHeight = 0; /// @is {int}
	visibleWidth = 0; /// @is {int}
	visibleHeight = 0; /// @is {int}
	
	// Private Vars
	__rebuildLevel = RichTextRebuildLvl.MAX; // For deferring the building of the RichText
	
	#endregion
	
	#region Functions - Getters
	
	/// -- get_character(index)
	/// Gets the character at the given position
	/// If the index is negative, it will search backwards
	///
	/// @param {int}  index  The index to get. Negative values will search backwards.
	///
	/// @returns {RichTextChar?}  The character, or `undefined` if this RichText has no text, or the index would go out of bounds
	static get_character = function(_index) {
		if (__rebuildLevel >= RichTextRebuildLvl.TEXT)
			self.rebuild_text();
		return array_at(characters, _index);
	};
	
	/// -- get_hidden_characters()
	/// Gets the number of currently hidden characters in this text
	/// i.e. Those that are not visible
	///
	/// @returns {int}  Number of hidden characters
	static get_hidden_characters = function() {
		return is_infinity(visibleCharacters) ? 0 : (self.get_total_characters() - visibleCharacters);
	};
	
	/// -- get_hidden_lines()
	/// Gets the number of lines within this text hidden
	///
	/// @returns {int}  Number of lines hidden
	static get_hidden_lines = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.LINES)
			self.rebuild_lines();
		if (is_infinity(visibleCharacters))
			return 0;
		if (visibleCharacters <= 0)
			return array_length(lines);
		return array_length(lines) - (characters[visibleCharacters - 1].lineIndex + 1);
	};
	
	/// -- get_hidden_ratio()
	/// Gets the ratio of hidden characters relative to the number of characters in this text.
	/// e.g. 0 = all characters visible; 1 = no characters visible; 0.5 = half visible;
	///
	/// @returns {number}  The faction of hidden to total characters
	static get_hidden_ratio = function() {
		return 1 - self.get_visible_ratio();
	};
	
	/// -- get_last_visible_character()
	/// Gets the last visible character currently in the RichText
	///
	/// @returns {RichTextChar?}  The character, or `undefined` if no characters are visible
	static get_last_visible_character = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.TEXT)
			self.rebuild_text();
		if (is_infinity(visibleCharacters))
			return array_at(characters, -1);
		if (visibleCharacters == 0)
			return undefined;
		return array_at(characters, visibleCharacters - 1);
	};
	
	/// -- get_total_characters()
	/// Gets the total number of characters in this text
	///
	/// @returns {int}  Total number of characters
	static get_total_characters = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.TEXT)
			self.rebuild_text();
		return array_length(characters);
	};
	
	/// -- get_total_lines()
	/// Gets the total number of lines in this text
	///
	/// @returns {int}  Total number of lines
	static get_total_lines = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.LINES)
			self.rebuild_lines();
		return array_length(lines);
	};
	
	/// -- get_visible_characters()
	/// Gets the number of characters visible within this text
	///
	/// @returns {int}  Number of characters visible
	static get_visible_characters = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.TEXT)
			self.rebuild_text();
		if (is_infinity(visibleCharacters))
			return array_length(characters);
		return visibleCharacters;
	};
	
	/// -- get_visible_lines()
	/// Gets the number of lines within this text visible
	///
	/// @returns {int}  Number of lines visible
	static get_visible_lines = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.LINES)
			self.rebuild_lines();
		if (is_infinity(visibleCharacters))
			return array_length(lines);
		if (visibleCharacters <= 0)
			return 0;
		return characters[visibleCharacters - 1].lineIndex + 1;
	};
	
	/// -- get_visible_ratio()
	/// Returns the ratio of visible characters relative to the number of characters in this text.
	/// e.g. 0 = no characters visible; 1 = all characters visible; 0.5 = half visible;
	///
	/// @returns {number}  The faction of visible to total characters
	static get_visible_ratio = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.TEXT)
			self.rebuild_text();
		if (is_infinity(visibleCharacters))
			return 1;
		var _textLength = array_length(characters);
		return (_textLength == 0) ? 1 : clamp(visibleCharacters / _textLength, 0, 1);
	};
	
	/// -- is_animated()
	/// Returns if this RichText is currently animating
	///
	/// @returns {bool}  Whether this RichText is animated (true) or not (false)
	static is_animated = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.TEXT)
			self.rebuild_text();
		return array_any(characters, function(_char, i) /*=>*/ {return _char.is_animated()}, 0, visibleCharacters);
	};
	
	#endregion
	
	#region Functions - Setters
	
	/// -- set_align(align_h, align_v)
	/// Sets text align
	///
	/// @param {horizontal_alignment}  align_h  Horizontal alignment
	/// @param {vertical_alignment}  align_v  Vertical alignment
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_align = function(_alignH, _alignV) {
		alignH = _alignH;
		alignV = _alignV;
		self.mark_rebuild_level(RichTextRebuildLvl.POSITION);
		return self;
	};
	
	/// -- set_default_colour(colour, refresh_text)
	/// Sets the default text colour for this RichText
	///
	/// @param {int}  colour  The colour to use as the default
	/// @param {bool}  [refresh_text]  Whether this should cause a text rebuild. Defaults to false.
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_default_colour = function(_col, _refresh = false) {
		defaultColour = _col;
		if (_refresh)
			self.mark_rebuild_level(RichTextRebuildLvl.TEXT);
		return self;
	};
	
	/// -- set_dynamic_size(value)
	/// Sets how the RichText should be sized in relation to how many characters are visible
	///
	/// @param {bool}  value  If the RichText should take into account visible characters (true) or assume all are visible (false)
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_dynamic_size = function(_value) {
		dynamicSize = bool(_value);
		self.mark_rebuild_level(RichTextRebuildLvl.SIZE);
		return self;
	};
	
	/// -- set_font(new_font)
	/// Sets the font to use for this RichText
	///
	/// @param {font}  new_font  The new font to use
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_font = function(_newFont) {
		font = _newFont;
		self.mark_rebuild_level(is_infinity(maxWidth) ? RichTextRebuildLvl.SIZE : RichTextRebuildLvl.LINES);
		return self;
	};
	
	/// -- set_letter_spacing(value)
	/// Sets the space inbetween letters
	///
	/// @param {int}  value  The new letter spacing
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_letter_spacing = function(_value) {
		letterSpacing = _value;
		self.mark_rebuild_level(is_infinity(maxWidth) ? RichTextRebuildLvl.SIZE : RichTextRebuildLvl.LINES);
		return self;
	};
	
	/// -- set_line_spacing(value)
	/// Sets the space inbetween lines
	///
	/// @param {int}  value  The new line spacing
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_line_spacing = function(_value) {
		lineSpacing = _value;
		self.mark_rebuild_level(RichTextRebuildLvl.SIZE);
		return self;
	};
	
	/// -- set_max_width(value)
	/// Sets the maximum width for this RichText
	///
	/// @param {int}  value  The new width
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_max_width = function(_value) {
		if (_value < 0)
			_value = infinity;
		maxWidth = _value;
		self.mark_rebuild_level(RichTextRebuildLvl.LINES);
		return self;
	};
	
	/// -- set_text(text)
	/// Sets the text for this RichText
	///
	/// @param {string}  text  The new text
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_text = function(_text) {
		inputString = _text;
		self.mark_rebuild_level(RichTextRebuildLvl.TEXT);
		return self;
	};
	
	/// -- set_visible_characters(value)
	/// Sets the number of characters visible within this RichText
	///
	/// @param {int}  value  The number of characters visible
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_visible_characters = function(_value) {
		visibleCharacters = (_value < 0 || is_infinity(_value))
			? infinity
			: min(_value, array_length(characters));
		if (dynamicSize)
			self.mark_rebuild_level(RichTextRebuildLvl.SIZE);
		return self;
	};
	
	/// -- set_visible_ratio(value)
	/// Returns the ratio of visible characters relative to the number of characters in this text.
	/// e.g. 0 = no characters visible; 1 = all characters visible; 0.5 = half visible;
	///
	/// @param {number}  value  the ratio of visible characters
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static set_visible_ratio = function(_value) {
		visibleCharacters = (_value < 0 || is_infinity(_value))
			? infinity
			: floor(array_length(characters) * clamp(_value, 0, 1));
		if (dynamicSize)
			self.mark_rebuild_level(RichTextRebuildLvl.SIZE);
		return self;
	};
	
	#endregion
	
	#region Functions - Adding Characters/Lines
	
	// Private, as you shouldn't be using this
	
	/// -- __add_button(input)
	/// Appends a button onto this RichText instance
	///
	/// @param {int}  input  Which input action this button should correspond to. (see the InputActions enum)
	///
	/// @returns {RichTextChar_Button}  The newly created RichTextChar_Button
	static __add_button = function(_input) {
		var _char = new RichTextChar_Button(_input, styler);
		return self.__add_character(_char);
	};
	
	/// -- __add_character(char)
	/// Appends a RichTextChar onto this RichText instance
	///
	/// @param {RichTextChar}  char  The RichTextChar to add
	///
	/// @returns {RichTextChar}  The RichTextChar added
	static __add_character = function(_char) {
		_char.richText = self;
		_char.textPosition = array_length(characters);
		array_push(characters, _char);
		styler.delay = 0;
		styler.tags = "";
		return _char;
	};
	
	/// -- __add_emoji(sprite, frame)
	/// Appends an emoji/sprite onto this RichText instance
	///
	/// @param {sprite}  sprite  The sprite to add
	/// @param {int}  [frame]  Which frame of the sprite to use. Defaults to the first frame.
	///
	/// @returns {RichTextChar_Emoji}  The newly created RichTextChar_Emoji
	static __add_emoji = function(_sprite, _frame = 0) {
		var _char = new RichTextChar_Emoji(_sprite, _frame, styler);
		return self.__add_character(_char);
	};
	
	/// -- add_glyph(glyph)
	/// Appends a glyph onto this RichText instance as a new RichTexChar
	///
	/// @param {string}  glyph  The string char to add
	///
	/// @returns {RichTextChar_Glyph}  The newly created RichTextChar_Glyph
	static __add_glyph = function(_glyph) {
		var _char = new RichTextChar_Glyph(_glyph, styler);
		return self.__add_character(_char);
	};
	
	/// -- add_line()
	/// Appends a new line onto this RichText instance
	///
	/// @returns {RichTextLine}  The newly created RichTextLine
	static __add_line = function() {
		var _line = new RichTextLine();
		_line.richText = self;
		_line.index = array_length(lines);
		array_push(lines, _line);
		return _line;
	};
	
	#endregion
	
	#region Functions - Building
	
	/// -- mark_rebuild_level(level)
	/// Sets the degree to which this RichText will need to rebuild itself
	static mark_rebuild_level =  function(_level) {
		_level = clamp(_level, 0, RichTextRebuildLvl.MAX);
		__rebuildLevel = max(__rebuildLevel, _level);
		return self;
	};
	
	/// -- rebuild_lines()
	/// Generates the lines for this RichText
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static rebuild_lines = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.TEXT)
			self.rebuild_text();
		if (DEBUG_ENABLED) {
			show_debug_message("[RichText] Rebuilding lines...");
			var _timer = get_timer();
		}
		
		var _storeFont = draw_get_font();
		draw_set_font(font);
		array_clear(lines);
		
		var _textLength = array_length(characters),
			i = 0;
		while (i < _textLength) {
			var _line = self.__add_line();
			i = _line.rebuild_text(i);
		}
		
		draw_set_font(_storeFont);
		__rebuildLevel = RichTextRebuildLvl.SIZE;
		if (DEBUG_ENABLED)
			show_debug_message($"[RichText] ...lines rebuilt ({(get_timer() - _timer) / 1000}ms)");
		return self;
	};
	
	/// -- rebuild_position()
	/// Generates the positions within this RichText
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static rebuild_position = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.SIZE)
			self.rebuild_size();
		if (DEBUG_ENABLED) {
			show_debug_message("[RichText] Rebuilding position...");
			var _timer = get_timer();
		}
		
		var _lineY = 0;
		var i = 0; repeat(array_length(lines)) {
			var _line = lines[i],
				_widthDiff = visibleWidth - _line.visibleWidth;
			_line.rebuild_position();
			_line.y = _lineY;
			switch (alignH) {
				case fa_left: _line.x = 0; break;
				case fa_center: _line.x = _widthDiff / 2; break;
				case fa_right: _line.x = _widthDiff; break;
			}
			_lineY += _line.totalHeight + lineSpacing;
			i++;
		}
		
		switch (alignH) {
			case fa_left: x = 0; break;
			case fa_center: x = -visibleWidth / 2; break;
			case fa_right: x = -visibleWidth; break;
		}
		switch (alignV) {
			case fa_top: y = 0; break;
			case fa_middle: y = -visibleHeight / 2; break;
			case fa_bottom: y = -visibleHeight; break;
		}
		
		__rebuildLevel = RichTextRebuildLvl.NONE;
		if (DEBUG_ENABLED)
			show_debug_message($"[RichText] ...position rebuilt ({(get_timer() - _timer) / 1000}ms)");
		return self;
	};
	
	static rebuild_size = function() {
		if (__rebuildLevel >= RichTextRebuildLvl.LINES)
			self.rebuild_lines();
		if (DEBUG_ENABLED) {
			show_debug_message("[RichText] Rebuilding size...");
			var _timer = get_timer();
		}
		
		var _storeFont = draw_get_font();
		draw_set_font(font);
		totalWidth = 0;
		totalHeight = 0;
		visibleWidth = 0;
		visibleHeight = 0;
		
		var i = 0; repeat(array_length(lines)) {
			var _line = lines[i];
			_line.rebuild_size();
			totalWidth = max(totalWidth, _line.totalWidth);
			totalHeight += _line.totalHeight + lineSpacing;
			visibleWidth = max(visibleWidth, _line.visibleWidth);
			visibleHeight += _line.visibleHeight + lineSpacing * (_line.visibleHeight > 0);
			i++;
		}
		totalHeight = max(0, totalHeight - lineSpacing);
		visibleHeight = max(0, visibleHeight - lineSpacing);
		
		__rebuildLevel = RichTextRebuildLvl.POSITION;
		draw_set_font(_storeFont);
		if (DEBUG_ENABLED)
			show_debug_message($"[RichText] ...size rebuilt ({(get_timer() - _timer) / 1000}ms)");
		return self;
	};
	
	/// -- rebuild_text()
	/// Generates the characters within this RichText
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static rebuild_text = function() {
		if (DEBUG_ENABLED) {
			show_debug_message("[RichText] Rebuilding text...");
			var _timer = get_timer();
		}
		
		var _storeFont = draw_get_font();
		draw_set_font(font);
		array_clear(characters);
		array_clear(lines);
		self.reset_styler();
		
		var _textLength = string_length(inputString),
			i = 1;
		while (i <= _textLength) {
			var _char = string_char_at(inputString, i);
			if (_char != "<") { // Is this a regular character?
				self.__add_glyph(_char);
				i++;
				continue;
			}
			
			// "<" means the start of a tag, now to find the end
			var _endTagPos = string_pos_ext(">", inputString, i);
			if (_endTagPos == 0)
				show_error($"Unclosed tag while building RichText with string - \"{inputString}\"", true);
			
			// Read the tag to get the data
			var _tagData = string_split(string_copy(inputString, i + 1, (_endTagPos - i) - 1), "|");
			switch (_tagData[0]) {
				case "br": self.__add_glyph("\n"); break;
				case "lb": self.__add_glyph("<"); break;
				case "rb": self.__add_glyph(">"); break;
				
				case "rgb": self.__process_colour(make_colour_rgb(_tagData[1], _tagData[2], _tagData[3]), array_length(_tagData) >= 5); break;
				case "hsv": self.__process_colour(make_colour_hsv(_tagData[1], _tagData[2], _tagData[3]), array_length(_tagData) >= 5); break;
				case "col":
				case "C":
					var _col = array_at(_tagData, 1) ?? "reset";
					if (_col == "reset")
						styler.blend = defaultColour;
					else
						self.__process_colour(colourLookup[$ _col] ?? hex_to_dec(_col), array_length(_tagData) >= 3);
					break;
				case "rainbow":
				case "R":
					self.__process_rainbow(array_length(_tagData) >= 2);
					break;
				
				case "idle": case "M0": styler.motion = RichTextMotion.IDLE; break;
				case "shake": case "M1": self.__process_motion(RichTextMotion.SHAKE, array_length(_tagData) >= 2); break;
				case "wave": case "M2": self.__process_motion(RichTextMotion.WAVE, array_length(_tagData) >= 2); break;
				case "tornado": case "M3": self.__process_motion(RichTextMotion.TORNADO, array_length(_tagData) >= 2); break;
				case "twitch": case "M4": styler.motion = RichTextMotion.TWITCH; break;
				
				case "sprite":
				case "spr":
				case "S":
					if (asset_get_type(_tagData[1]) != asset_sprite)
						show_error($"non-sprite supplied as an emoji while building RichText with string - \"{inputString}\"", true);
					var _spriteIndex = asset_get_index(_tagData[1]),
						_spriteFrame = real(array_at(_tagData, 2) ?? "0");
					self.__add_emoji(_spriteIndex, _spriteFrame);
					break;
				
				case "button":
				case "but":
				case "B":
					var _inputIndex = real(_tagData[1]);
					self.__add_button(_inputIndex);
					break;
				
				case "align": styler.alignV = alignLookup[$ _tagData[1]]; break;
				case "glyphmod": styler.glyphMod = real(array_at(_tagData, 1) ?? "0"); break;
				case "delay":
				case "D":
					var _delay = _tagData[1];
					if (string_ends_with(_delay, "s")) {
						_delay = string_digits(_delay);
						_delay = real(_delay) * game_get_speed(gamespeed_fps);
					} else {
						_delay = real(_delay);
					}
					styler.delay = ceil(_delay);
					break;
				
				default: styler.tags += ";" + string_join_ext("|", _tagData); break;
			}
			
			i += (_endTagPos - i) + 1;
		}
		
		draw_set_font(_storeFont);
		if (!is_infinity(visibleCharacters))
			visibleCharacters = clamp(visibleCharacters, 0, array_length(characters));
		__rebuildLevel = RichTextRebuildLvl.LINES;
		if (DEBUG_ENABLED)
			show_debug_message($"[RichText] ...text rebuilt ({(get_timer() - _timer) / 1000}ms)");
		return self;
	};
	
	/// -- __process_colour(colour, enable_gradient)
	/// Processes a colour tag
	///
	/// @param {int}  colour  The colour to apply to the styler
	/// @param {bool}  [enable_gradient]  Whether to apply a gradient flag. Defaults to false.
	static __process_colour = function(_col, _gradient = false) {
		styler.blend = _col;
		if (_gradient)
			styler.blend |= (RichTextColourFlag.GRADIENT << 24);
	};
	
	/// -- __process_motion(motion, tag_data)
	/// Processes a motion tag
	///
	/// @param {int}  motion  The type of motion to apply to the styler
	/// @param {bool}  [is_uniform]  Whether the motion is uniform or not. Defaults to false.
	static __process_motion = function(_motion, _isUniform = false) {
		styler.motion = _motion;
		if (_isUniform)
			styler.motion |= (1 << 4);
	};
	
	/// -- __process_rainbow(is_uniform)
	/// Processes a rainbow tag
	///
	/// @param {bool}  [is_uniform]  Whether the rainbow is uniform or not. Defaults to false.
	static __process_rainbow = function(_isUniform = false) {
		styler.blend = (RichTextColourFlag.RAINBOW << 24);
		if (_isUniform)
			styler.blend |= (1 << 28);
	};
	
	#endregion
	
	#region Functions - Other
	
	/// -- apply_font_preset(font)
	/// Sets the font of this RichText, and applies other settings accordingly
	///
	/// @param {font}  font  The font to use
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static apply_font_preset = function(_font) {
		self.set_font(_font);
		self.set_letter_spacing(0);
		self.set_line_spacing(0);
		textShadow = false;
		
		switch (_font) {
			case -1: // Built-In Fallback Font
				self.set_line_spacing(-8);
				textShadow = true;
				break;
		}
		
		return self;
	};
	
	/// -- build()
	/// Rebuilds this RichText entirely
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static build = function() {
		self.rebuild_text();
		self.rebuild_lines();
		self.rebuild_size();
		self.rebuild_position();
		return self;
	};
	
	/// -- change_visible_characters(shift)
	/// Changes the number of characters visible within this RichText
	///
	/// @param {int}  shift  Change the number of characters visible by this amount
	///
	/// @returns {RichText}  A reference to this struct. Useful for method chaining.
	static change_visible_characters = function(_shift) {
		if (!is_infinity(visibleCharacters))
			visibleCharacters = clamp(visibleCharacters + _shift, 0, array_length(characters));
		if (dynamicSize)
			self.mark_rebuild_level(RichTextRebuildLvl.SIZE);
		return self;
	};
	
	/// -- draw(x, y)
	/// Draws the text at the specified location, applying effects where used
	///
	/// @param {number}  x  x-position to draw at
	/// @param {number}  y  y-position to draw at
	static draw = function(_x, _y) {
		if (__rebuildLevel >= RichTextRebuildLvl.POSITION)
			self.rebuild_position();
		if (visibleCharacters <= 0)
			return;
		
		_x += x;
		_y += y;
		
		if (debugDraw && DEBUG_ENABLED)
			self.draw_debug(_x, _y);
		
		var _storeFont = draw_get_font(),
			_storeAlignH = draw_get_halign(),
			_storeAlignV = draw_get_valign();
		
		draw_set_font(font);
		draw_reset_text_align();
		
		var i = 0; repeat(self.get_visible_characters()) {
            characters[i].draw(_x, _y);
            i++;
        }
        
        draw_set_font(_storeFont);
        draw_set_text_align(_storeAlignH, _storeAlignV);
	};
	
	/// -- draw_debug(x, y)
	/// Debug helper function. Draws the bounds within both the RichText itself, and its lines
	///
	/// @param {number}  x  x-position to draw at
	/// @param {number}  y  y-position to draw at
	static draw_debug = function(_x, _y) {
		var _width = min(visibleWidth, maxWidth);
		draw_rectangle_colour(_x, _y, _x + _width - 1, _y + visibleHeight - 1, c_white, c_white, c_white, c_white, true);
		
		var i = 0; repeat(array_length(lines)) {
			lines[i].draw_debug(_x, _y);
			i++;
		}
	};
	
	/// -- draw_ext(x, y, scale_x, scale_y, angle, alpha)
	/// Draws the text at the specified location, with scaling, roation, & alpha
	///
	/// @param {number}  x  x-position to draw at
	/// @param {number}  y  y-position to draw at
	/// @param {number}  scale_x  horizontal scaling
	/// @param {number}  scale_y  vertical scaling
	/// @param {number}  angle  the rotation of the text
	/// @param {number}  alpha  the alpha of the text
	static draw_ext = function(_x, _y, _scaleX, _scaleY, _angle, _alpha) {
		if (_alpha <= 0 || _scaleX == 0 || _scaleY == 0)
			return;
		
		var _matWorld = matrix_get(matrix_world),
			_prevAlpha = draw_get_alpha();
		matrix_stack_push(matrix_build(_x, _y, 0, 0, 0, _angle, 1, 1, 1));
		matrix_stack_push(matrix_build(0, 0, 0, 0, 0, 0, _scaleX, _scaleY, 1));
		matrix_set(matrix_world, matrix_stack_top());
		draw_set_alpha(_alpha);
		
		self.draw(0, 0);
		
		matrix_stack_pop();
		matrix_stack_pop();
		matrix_set(matrix_world, _matWorld);
		draw_set_alpha(_prevAlpha);
	};
	
	/// -- draw_shear(x, y, shear_x, shear_y)
	/// Draws the text at the specified location, also applying a shearing effect
	///
	/// @param {number}  x  x-position to draw at
	/// @param {number}  y  y-position to draw at
	/// @param {number}  shear_x  shear rate of x-axis
	/// @param {number}  shear_y  shear rate of y-axis
	static draw_shear = function(_x, _y, _shearX, _shearY) {
		var _matShear = matrix_build_identity();
		_matShear[4] = _shearX;
		_matShear[1] = _shearY;
		_matShear[12] = _x;
		_matShear[13] = _y;
		var _matWorld = matrix_get(matrix_world);
		
		matrix_stack_push(_matShear);
		matrix_set(matrix_world, matrix_stack_top());
		
		self.draw(0, 0);
		
		matrix_stack_pop();
		matrix_set(matrix_world, _matWorld);
	};
	
	/// -- reset_styler()
	/// Updates characters in the text
	static reset_styler = function() {
		styler.blend = defaultColour;
		styler.motion = RichTextMotion.IDLE;
		styler.alignV = fa_middle;
		styler.glyphMod = RichTextGlyphMod.NONE;
		styler.delay = 0;
		styler.tags = "";
	};
	
	/// -- split_lines_by_height(max_height)
	/// Splits the lines of this RichText, using the max height provided
	///
	/// @param {int}  max_height  Maximum height each page can be
	///
	/// @returns {array<array<RichTextLine>>}  An array of "pages", each with an array of lines
	static split_lines_by_height = function(_maxHeight) {
		if (__rebuildLevel >= RichTextRebuildLvl.SIZE)
			self.rebuild_size();
		if (totalHeight <= _maxHeight)
			return [ lines ];
		
		var _pages = [],
			_thisPage = [],
			_pageHeight = 0;
		var i = 0; repeat(array_length(lines)) {
			var _line = lines[i];
			
			if (_pageHeight + _line.totalHeight + lineSpacing > _maxHeight && _pageHeight > 0) {
				array_push(_pages, _thisPage);
				_thisPage = [];
				_pageHeight = 0;
			}
			
			array_push(_thisPage, _line);
			_pageHeight += _line.totalHeight + lineSpacing;
			
			i++;
		}
		if (array_length(_thisPage) > 0)
			array_push(_pages, _thisPage);
		
		return _pages;
	};
	
	/// -- update()
	/// Updates characters in the text
	static update = function() {
		if (visibleCharacters <= 0)
			return;
		if (__rebuildLevel >= RichTextRebuildLvl.LINES)
			self.rebuild_lines();
		
		var i = 0; repeat(self.get_total_lines()) {
            lines[i].update();
            i++;
        }
		var i = 0; repeat(self.get_visible_characters()) {
            characters[i].update();
            i++;
        }
        timer++;
	};
	
	#endregion
}

/// @func RichTextLine()
/// @desc Represents a line of RichText
function RichTextLine() constructor {
	#region Variables
	
	// General
	richText = undefined; /// @is {RichText} The RichText instance this line is bound to
	index = 0; /// @is {int}
	characters = []; /// @is {array<RichTextChar>}
	
	// Positioning (relative to the RichText it's bounded to)
	x = 0;
	y = 0;
	
	// Size
	totalWidth = 0; /// @is {int}
	totalHeight = 0; /// @is {int}
	visibleWidth = 0; /// @is {int}
	visibleHeight = 0; /// @is {int}
	
	// Other
	shakeX = 0;
	shakeY = 0;
	
	#endregion
	
	#region Functions - Rebuilding
	
	/// -- build(start_at)
	/// Rebuilds this RichText entirely
	///
	/// @param {int}  start_at  The character position within the RichText to start at
	///
	/// @returns {int}  The last character position touched by this line
	static rebuild_text = function(_startAt) {
		array_clear(characters);
		
		var _textLength = array_length(richText.characters);
		if (_textLength <= 0 || _startAt >= _textLength)
			return _startAt;
		
		var _lineLength = 0,
			_lineWidth = 0,
			_cachedLineLength = 0,
			_cachedLineWidth = 0,
			_nextChar = undefined,
			_spaceChar = undefined,
			i = _startAt;
		
		while (i < _textLength) {
			_nextChar = richText.characters[i];
			_nextChar.refresh_size();
			
			if (_nextChar.is_whitespace()) {
				_spaceChar = _nextChar;
				_cachedLineLength = _lineLength;
				_cachedLineWidth = _lineWidth;
			}
			if (_lineWidth + _nextChar.width + richText.letterSpacing > richText.maxWidth || _nextChar.is_linebreak()) {
				if (!is_undefined(_spaceChar)) {
					_lineLength = _cachedLineLength + 1;
					_lineWidth = _cachedLineWidth + _spaceChar.width + richText.letterSpacing;
				}
				break;
			}
			
			_lineWidth += _nextChar.width + richText.letterSpacing;
			_lineLength++;
			i++;
		}
		
		var i = _startAt; repeat(_lineLength) {
			self.__add_character(richText.characters[i]);
			i++;
		}
		
		if (DEBUG_ENABLED)
			show_debug_message($"Line Length: {_lineLength} - Line Width: {_lineWidth}");
		return _startAt + _lineLength;
	};
	
	/// -- rebuild_position()
	/// Recalculates the position of the characters bound to this line
	static rebuild_position = function() {
		var _charX = 0;
		var i = 0; repeat(array_length(characters)) {
			var _char = characters[i];
			_char.x = _charX;
			_charX += _char.width + richText.letterSpacing;
			
			switch (_char.alignV) {
				case fa_top: _char.y = 0; break;
				case fa_middle: _char.y = (totalHeight - _char.height) / 2; break;
				case fa_bottom: _char.y = totalHeight - _char.height; break;
			}
			
			i++;
		}
	};
	
	/// -- rebuild_size()
	/// Recalculates the position of the line
	static rebuild_size = function() {
		totalWidth = 0;
		totalHeight = 0;
		visibleWidth = 0;
		visibleHeight = 0;
		
		var _totalCharacters = array_length(characters),
			_mostVisChar = richText.dynamicSize ? richText.visibleCharacters : infinity;
		
		var i = 0; repeat(_totalCharacters) {
			var _char = characters[i],
				_charIsVisible = _char.textPosition < _mostVisChar;
			
			_char.refresh_size();
			visibleWidth += (_char.width + richText.letterSpacing) * _charIsVisible;
			visibleHeight = max(visibleHeight, _char.height * _charIsVisible);
			totalWidth += _char.width + richText.letterSpacing;
			totalHeight = max(totalHeight, _char.height);
			i++;
		}
		totalWidth = max(0, totalWidth - richText.letterSpacing);
		visibleWidth = max(0, visibleWidth - richText.letterSpacing);
		
		// If the last character in the line is a whitespace (" "), treat its width as 0.
		// (This is so middle/right aligments don't look off)
		var _endChar = array_last(characters);
		if (_endChar.is_whitespace()) {
			totalWidth -= (_endChar.width + richText.letterSpacing);
			visibleWidth -= (_endChar.width + richText.letterSpacing) * (_endChar.textPosition < _mostVisChar);
			_endChar.width = 0;
		}
	};
	
	#endregion
	
	#region Functions - Other
	
	/// -- __add_character(character)
	/// Appends a RichTextChar onto this line
	///
	/// @param {RichTextChar}  character  The RichTextChar to add
	///
	/// @returns {RichTextChar}  The RichTextChar added
	static __add_character = function(_character) {
		_character.line = self;
		_character.lineIndex = index;
        _character.linePosition = array_length(characters);
        array_push(characters, _character);
        
        return _character;
	};
	
	/// -- draw_debug(x, y)
	/// Debug helper function. Draws the bounds within this line
	///
	/// @param {number}  x  x-position to draw at
	/// @param {number}  y  y-position to draw at
	static draw_debug = function(_x, _y) {
		if (visibleWidth <= 0 || visibleHeight <= 0)
			return;
		
		_x += x;
		_y += y;
		draw_rectangle_colour(_x, _y, _x + visibleWidth - 1, _y + visibleHeight - 1, c_aqua, c_fuchsia, c_yellow, c_black, true);
	};
	
	/// -- set_index(index)
	/// Sets this line's index - which line it is in its assigned RichText
	//
	/// @param {int}  index  The new index for the line
	static set_index = function(_index) {
		index = _index;
		
		var i = 0; repeat(array_length(characters)) {
			characters[i].lineIndex = index;
			i++;
		}
	};
	
	/// -- update()
	/// Updates various parameters on this line
	static update = function() {
		if (richText.timer & 3 == 0) {
			shakeX = irandom_range(-1, 1);
			shakeY = irandom_range(-1, 1);
		}
	};
	
	#endregion
}

/// @func RichTextChar(styler)
/// @desc Represents a character within a RichText instance
///
/// @param {struct}  [styler]  The styler to apply to the character. Defaults to an empty struct.
function RichTextChar(_styler = {}) constructor {
	#region Variables
	
	// Parent data
	richText = undefined; /// @is {RichText} The RichText instance this char is bound to
	line = undefined; /// @is {RichTextLine} The line this char is bound to
	textPosition = 0; /// @is {int} Position in the RichText
	lineIndex = 0; /// @is {int} Which line is this on?
	linePosition = 0; /// @is {int} The position within the given line
	
	// Positioning (relative to its assigned line)
	x = 0;
	y = 0;
	motionX = 0;
	motionY = 0;
	
	// Size
	width = 0; /// @is {int}
	height = 0; /// @is {int}
	
	// Stylings
	blend = c_white;
	motion = _styler[$ "motion"] ?? RichTextMotion.IDLE; /// @is {int}
	alignV = _styler[$ "alignV"] ?? fa_middle; /// @is {vertical_alignment}
	delay = _styler[$ "delay"] ?? 0; /// @is {int}
	tags = _styler[$ "tags"] ?? ""; /// @is {string}
	
	// Other
	twitchCounter = (motion == RichTextMotion.TWITCH)
		? 500 + irandom_range(-400, 400)
		: 0;
	
	#endregion
	
	#region Functions - Getters
	
	/// -- get_colour()
	/// Gets this character's current colour
	///
	/// @returns {int}  The current colour of this character
	static get_colour = function() {
		return blend;
	};
	
	/// -- get_motion_timer()
	/// Gets this character's time in relation to motion
	///
	/// @returns {int}  The timer for the character's motion
	static get_motion_timer = function() {
		var _offset = self.is_motion_uniform() ? lineIndex : textPosition;
		return (richText.timer + (_offset << 3)) >> 3;
	};
	
	/// -- get_tags()
	/// Gets a list of tags assigned to this characters
	///
	/// @returns {array<string>}  An array of the tags assigned to this character
	static get_tags = function() {
		return string_split(tags, ";", true);
	};
	
	/// -- is_animated()
	/// Returns if this character is animated
	///
	/// @returns {bool}  Whether this character is animated (true) or not (false)
	static is_animated = function() {
		return motion > 0;	
	};
	
	/// -- is_linebreak()
	/// Returns if this character is a linebreak
	///
	/// @returns {bool}  Whether this character is a linebreak (true) or not (false)
	static is_linebreak = function() {
		return false;
	};
	
	/// -- is_motion_uniform()
	/// Returns if this character's motion is individual or not
	///
	/// @returns {bool}  Whether this character is uniform with its line (true) or is individual (false)
	static is_motion_uniform = function() {
		return bool(motion >> 4);
	};
	
	/// -- is_whitespace()
	/// Returns if this character is whitespace
	///
	/// @returns {bool}  Whether this character is whitespace (true) or not (false)
	static is_whitespace = function() {
		return false;
	};
	
	#endregion
	
	#region Functions - Other
	
	/// -- draw(x, y)
	/// Draws this character
	///
	/// @param {number}  x  x-position to draw at
	/// @param {number}  y  y-position to draw at
	static draw = function(_x, _y)  {
		/* Virtual Function */
	};
	
	/// -- refresh_size()
	/// Refreshes this character's size
	static refresh_size = function() {
		/* Virtual Function */
	};
	
	/// -- update()
	/// Updates various parameters on this character
	static update = function() {
		self.update_motion();
	};
	
	/// -- update_motion()
	/// Updates this character's motion
	static update_motion = function() {
		switch (motion & 0xF) {
			case RichTextMotion.SHAKE:
				if (richText.timer & 3 == 0) {
					if (self.is_motion_uniform()) {
						motionX = line.shakeX;
						motionY = line.shakeY;
					} else {
						motionX = irandom_range(-1, 1);
						motionY = irandom_range(-1, 1);
					}
				}
				break;
			case RichTextMotion.WAVE:
				motionY = round(sin(self.get_motion_timer()));
				break;
			case RichTextMotion.TORNADO:
				var _tornadoVal = self.get_motion_timer();
				motionX = round(cos(_tornadoVal));
				motionY = round(sin(_tornadoVal));
				break;
			case RichTextMotion.TWITCH:
				if (--twitchCounter <= 0) {
					motionX = irandom_range(-1, 1);
					motionY = irandom_range(-1, 1);
					twitchCounter = 500 + irandom_range(-400, 400);
				} else {
					motionX = 0;
					motionY = 0;
				}
				break;
			default:
				motionX = 0;
				motionY = 0;
				break;
		}
	};
	
	#endregion
}

/// @func RichTextChar_Glyph(glyph, styler)
/// @desc Represents a string character (e.g. "A")
///
/// @param {string}  glyph  The glyph that represents this character
/// @param {struct}  [styler]  The styler to apply to the character. Defaults to an empty struct.
function RichTextChar_Glyph(_glyph, _styler = {}): RichTextChar(_styler) constructor {
    #region Variables
	
	// General
	glyph = _glyph; /// @is {string}
	width = string_width(glyph); /// @is {int}
	height = string_height(glyph); /// @is {int}
	
	// Stylings
	blend = _styler[$ "blend"] ?? c_white;
	modType = _styler[$ "glyphMod"] ?? RichTextGlyphMod.NONE;
	profanityGlyph = (modType == RichTextGlyphMod.PROFANITY) ? string_random_char("@?$%&*!#") : "#";
	
	#endregion
	
	#region Fuctions - Getters
	
	static get_colour = function() {
		if (self.get_colour_flag() != RichTextColourFlag.RAINBOW)
			return blend & 0xFFFFFF;
		
		var _rainbowIsUniform = bool(blend >> 28),
			_rainbowOffset = _rainbowIsUniform ? lineIndex : textPosition,
			_rainbowTimer = (richText.timer + (_rainbowOffset << 3)) >> 4,
			_rainbowIndex = _rainbowTimer mod richText.rainbowLookupSize;
		return richText.rainbowLookup[_rainbowIndex];
	};
	
	static get_colour_flag = function() {
		return (blend >> 24) & 0xF;
	};
	
	static get_glyph = function() {
		switch (modType) {
			case RichTextGlyphMod.BINARY:
				var _glitchIndex = (lineIndex << 1) + (linePosition << 3);
				var _isGlitching = (_glitchIndex & 1)
					? ((richText.timer - _glitchIndex) mod 90 > 45)
					: ((richText.timer + _glitchIndex) mod 90 < 45);
				
				if (_isGlitching)
					return (((richText.timer - _glitchIndex * 77) >> 4) & 1) ? "1" : "0";
				break;
			case RichTextGlyphMod.CAPJITTER:
				var _cycle = (textPosition & 1)
					? richText.timer + (linePosition << 3) - (textPosition << 1) + (lineIndex << 2)
					: richText.timer - (linePosition << 3) + (textPosition << 1) - (lineIndex << 2);
				if (_cycle & 127 <= 30)
					return (_cycle & 31 <= 16) ? string_upper(glyph) : string_lower(glyph);
				break;
			case RichTextGlyphMod.PROFANITY:
				return profanityGlyph;
		}
		
		return glyph;
	};
	
	static is_animated = function() /*=>*/ {return motion > 0 || modType > 0 || self.get_colour_flag() == RichTextColourFlag.RAINBOW};
	static is_linebreak = function() /*=>*/ {return glyph == "\n"};
	static is_whitespace = function() /*=>*/ {return string_pos(glyph, " \n\t\v\f\r") != 0};
	
	#endregion
	
	#region Functions
	
	static draw = function(_x, _y) {
		if (self.is_whitespace())
			return;
		
		_x += x + line.x + motionX;
		_y += y + line.y + motionY;
		var _glyph = self.get_glyph();
		
		if (richText.textShadow)
			draw_text_colour(_x + 1, _y + 1, _glyph, c_black, c_black, c_black, c_black, draw_get_alpha());
		
		if (blend == c_white) {
			draw_text(_x, _y, _glyph);
		} else {
			var _col = self.get_colour(),
				_col2 = self.get_colour_flag() == RichTextColourFlag.GRADIENT ? c_white : _col;
			draw_text_colour(_x, _y, _glyph, _col, _col, _col2, _col2, draw_get_alpha());
		}
	};
	
	static refresh_size = function() {
		width = string_width_font(glyph, richText.font);
		height = string_height_font(glyph, richText.font);
	};
	
	static update = function() {
		if (modType == RichTextGlyphMod.PROFANITY && (richText.timer & 15) == 0)
			profanityGlyph = string_random_char("@?$%&*!#");
		
		self.update_motion();
	};
	
	#endregion
}

/// @func RichTextChar_Emoji(sprite, frame, styler)
/// @desc Represents an image within text
///
/// @param {sprite}  glyph  The sprite that represents this character
/// @param {int}  [frame]  Which frame of the sprite to use. Defaults to the first frame.
/// @param {struct}  [styler]  The styler to apply to the character. Defaults to an empty struct.
function RichTextChar_Emoji(_sprite, _frame = 0, _styler = {}): RichTextChar(_styler) constructor {
	#region Variables
	
	// General
	spriteIndex = _sprite; /// @is {sprite}
	imageIndex = _frame; /// @is {int}
	width = sprite_get_width(_sprite); /// @is {int}
	height = sprite_get_height(_sprite); /// @is {int}
	
	// Position
	offsetX = sprite_get_xoffset(_sprite);
	offsetY = sprite_get_yoffset(_sprite);
	
	#endregion
	
	#region Functions
	
	static draw = function(_x, _y) {
		_x += x + line.x + motionX + offsetX;
		_y += y + line.y + motionY + offsetY;
		draw_sprite(spriteIndex, imageIndex, _x, _y);
	};
	
	static refresh_size = function() {
		width = sprite_get_width(spriteIndex);
		height = sprite_get_height(spriteIndex);
	};
	
	#endregion
}

/// @func RichTextChar_Button(input, styler)
/// @desc Represents an input button/key
///
/// @param {int}  input  Which input action this button should correspond to. (see the InputActions enum)
/// @param {struct}  [styler]  The styler to apply to the character. Defaults to an empty struct.
function RichTextChar_Button(_input, _styler = {}): RichTextChar(_styler) constructor {
	#region Variables
	
	inputType = _input;
	
	width = sprite_get_width(sprInputPromptBlank); /// @is {int}
	height = sprite_get_height(sprInputPromptBlank); /// @is {int}
	
	#endregion
	
	#region Functions
	
	static draw = function(_x, _y) {
		_x += x + line.x + motionX;
		_y += y + line.y + motionY;
		draw_input_prompt(_x, _y, inputType);
	};
	
	static refresh_size = function() {
		width = sprite_get_width(sprInputPromptBlank);
		height = sprite_get_height(sprInputPromptBlank);
	};
	
	#endregion
}

/// @func create_richtext(text)
/// @desc Helper function for making a RichText instance.
///       Mainly so method chaining is possible right off a fresh instance.
///
/// @param {string}  text  The text for this RichText instance
///
/// @returns {RichText}  A RichText instance
function create_richtext(_text) {
    return new RichText(_text);
}
