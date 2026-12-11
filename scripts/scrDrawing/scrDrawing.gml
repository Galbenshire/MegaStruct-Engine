#region Healthbars

/// @func draw_mm_healthbar(x, y, value, colours, alphas, max_value)
/// @desc Draws a Mega Man style health/ammo bar
///
/// @param {number}  x  x-position to draw the healthbar
/// @param {number}  y  y-position to draw the healthbar
/// @param {number}  value  How full to draw the bar. In a [0 - 28] range.
/// @param {PaletteThreeTone}  colours  The palette of the bar
/// @param {PaletteThreeTone}  [alphas]  The opacity of each layer of the bar. Optional
/// @param {number}  [max_value]  Maximum value of the bar. Defaults to 28, the standard for MM health/ammo.
function draw_mm_healthbar(_x, _y, _value, _colours, _alphas, _maxValue = FULL_HEALTHBAR) {
	static _defaultAlphas = array_create(PaletteThreeTone.sizeof, 1);
	
	_value = clamp(ceil(_value), 0, _maxValue);
	_alphas ??= _defaultAlphas;
	
	draw_sprite_ext(sprHealthbar, 3, _x, _y, 1, _maxValue, 0, _colours[PaletteThreeTone.background], _alphas[PaletteThreeTone.background]);
	
	if (_value > 0) {
		_y += 2 * (_maxValue - _value);
		draw_sprite_ext(sprHealthbar, 2, _x, _y, 1, _value, 0, _colours[PaletteThreeTone.secondary], _alphas[PaletteThreeTone.secondary]);
		draw_sprite_ext(sprHealthbar, 1, _x, _y, 1, _value, 0, _colours[PaletteThreeTone.primary], _alphas[PaletteThreeTone.primary]);
	}
}

/// @func draw_mm_healthbar_horizontal(x, y, value, colours, alphas, max_value)
/// @desc Draws a Mega Man style health/ammo bar
///
/// @param {number}  x  x-position to draw the healthbar
/// @param {number}  y  y-position to draw the healthbar
/// @param {number}  value  How full to draw the bar. In a [0 - 28] range.
/// @param {PaletteThreeTone}  colours  The palette of the bar
/// @param {PaletteThreeTone}  [alphas]  The opacity of each layer of the bar. Optional
/// @param {number}  [max_value]  Maximum value of the bar. Defaults to 28, the standard for MM health/ammo.
function draw_mm_healthbar_horizontal(_x, _y, _value, _colours, _alphas, _maxValue = FULL_HEALTHBAR) {
	static _defaultAlphas = array_create(PaletteThreeTone.sizeof, 1);
	
	_value = clamp(ceil(_value), 0, _maxValue);
	_x += _maxValue * 2;
	_alphas ??= _defaultAlphas;
	
	draw_sprite_ext(sprHealthbar, 3, _x, _y, 1, _maxValue, -90, _colours[PaletteThreeTone.background], _alphas[PaletteThreeTone.background]);
	
	if (_value > 0) {
		_x -= 2 * (_maxValue - _value);
		draw_sprite_ext(sprHealthbar, 2, _x, _y, 1, _value, -90, _colours[PaletteThreeTone.secondary], _alphas[PaletteThreeTone.secondary]);
		draw_sprite_ext(sprHealthbar, 1, _x, _y, 1, _value, -90, _colours[PaletteThreeTone.primary], _alphas[PaletteThreeTone.primary]);
	}
}

#endregion

#region Rectangles

/// @func draw_rectangle_outline(x, y, width, height, colour, alpha)
/// @desc Draws an outline of a rectangle using a box outline sprite
///
/// @param {number}  x  x-position of the rectangle's top-left corner
/// @param {number}  y  y-position of the rectangle's top-left corner
/// @param {number}  width  width of the rectangle's bottom-right corner
/// @param {number}  height  height of the rectangle's bottom-right corner
/// @param {int}  colour  colour of the rectangle
/// @param {number}  alpha  Alpha value of the rectangle
function draw_rectangle_outline(_x/*:number*/, _y/*:number*/, _width/*:number*/, _height/*:number*/, _colour/*:int*/, _alpha/*:number*/) {
	draw_sprite_stretched_ext(sprBoxOutline, 0, _x, _y, _width, _height, _colour, _alpha);
}

/// @func draw_rectangle_solid(x, y, width, height, colour, alpha)
/// @desc Draws a solid rectangle using a dot sprite
///
/// @param {number}  x  x-position of the rectangle's top-left corner
/// @param {number}  y  y-position of the rectangle's top-left corner
/// @param {number}  width  width of the rectangle's bottom-right corner
/// @param {number}  height  height of the rectangle's bottom-right corner
/// @param {int}  colour  colour of the rectangle
/// @param {number}  alpha  Alpha value of the rectangle
function draw_rectangle_solid(_x/*:number*/, _y/*:number*/, _width/*:number*/, _height/*:number*/, _colour/*:int*/, _alpha/*:number*/) {
	draw_sprite_ext(sprDot, 0, _x, _y, _width, _height, 0, _colour, _alpha);
}

/// @func draw_rectangle_width_colour(x1, y1, x2, y2, width, col1, col2, col3, col4)
/// @desc Draws an outline of a rectangle with the lines at a given thickness & colour
///
/// @param {number}  x1  x-position of the rectangle's top-left corner
/// @param {number}  y1  y-position of the rectangle's top-left corner
/// @param {number}  x2  x-position of the rectangle's bottom-right corner
/// @param {number}  y2  y-position of the rectangle's bottom-right corner
/// @param {number}  width  thickness of the lines
/// @param {number}  col1  the colour of the top left corner
/// @param {number}  col2  the colour of the top right corner
/// @param {number}  col3  the colour of the bottom right corner
/// @param {number}  col4  the colour of the bottom left corner
function draw_rectangle_width_colour(_x1/*:number*/, _y1/*:number*/, _x2/*:number*/, _y2/*:number*/, _width/*:number*/, _col1/*:number*/, _col2/*:number*/, _col3/*:number*/, _col4/*:number*/) {
	draw_line_width_colour(_x1, _y1, _x2, _y1, _width, _col1, _col2); // Top
	draw_line_width_colour(_x1, _y2, _x2, _y2, _width, _col4, _col3); // Bottom
	draw_line_width_colour(_x1, _y1, _x1, _y2, _width, _col1, _col4); // Left
	draw_line_width_colour(_x2, _y1, _x2, _y2, _width, _col2, _col3); // Right
}

#endregion

#region American Versions (no u)

#macro draw_rectangle_width_color draw_rectangle_width_colour

#endregion
