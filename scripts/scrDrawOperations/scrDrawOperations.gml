// Functions relating to drawing, but don't directly draw anything themselves

#region Clipping Region (maybe not /*#as obsolete*/ /*#as I*/ thought)

/// @func draw_reset_clipping_region()
/// @desc Resets the clipping region defined using `draw_set_clipping_region`
function draw_reset_clipping_region() {
	gpu_set_stencil_enable(false);
	gpu_set_stencil_func(cmpfunc_always);
	gpu_set_stencil_pass(stencilop_keep);
	gpu_set_stencil_fail(stencilop_keep);
}

/// @func draw_set_clipping_region(x, y, width, height, invert)
/// @desc Sets up a clipping region where drawing can only occur within the bounds specified
///
/// @param {number}  x  The x coordinate of where to set the clipping region
/// @param {number}  y  The y coordinate of where to set the clipping region
/// @param {number}  width  The width of the clipping region
/// @param {number}  height  The height of the clipping region
/// @param {bool}  [invert]  Whether this region should restrict drawing within (true) or outside (false, default)
function draw_set_clipping_region(_x, _y, _width, _height, _invert = false) {
	// Enable the stencil buffer, and set the whole region to a value of 8
	gpu_set_stencil_enable(true);
	draw_clear_stencil(8);
	
	// Draw a rectangle to "carve out" a region from the stencil
	gpu_set_stencil_func(cmpfunc_always);
	gpu_set_stencil_pass(stencilop_zero);
	gpu_set_colorwriteenable(false, false, false, false);
	draw_rectangle(_x, _y, _x + _width, _y + _height, false);
	gpu_set_colorwriteenable(true, true, true, true);
	
	// Now set the stencil to only allow drawing within the carved out region
	// (or outside it, if set to invert)
	gpu_set_stencil_ref(4);
	gpu_set_stencil_func(_invert ? cmpfunc_lessequal : cmpfunc_greaterequal);
	gpu_set_stencil_pass(stencilop_replace);
}

#endregion

#region Colours

/// @func colour_normalize(colour)
/// @desc Converts a colour into a normalized array, where each colour channel is mapped from [0, 255] to [0, 1]
///
/// @param {int}  colour  The colour to normalize
///
/// @returns {ColourChannels}  The normalized colour
function colour_normalize(_colour) {
	return [
		colour_get_red(_colour) / 255,
		colour_get_green(_colour) / 255,
		colour_get_blue(_colour) / 255,
	];
}

/// @func colour_shift_hue(colour, shift)
/// @desc Shifts the hue of the given colour
function colour_shift_hue(_colour, _shift) {
	var _hue = colour_get_hue(_colour),
		_sat = colour_get_value(_colour),
		_val = colour_get_value(_colour);
	_hue = modf(_hue + _shift, 256);
	return make_colour_hsv(_hue, _sat, _val);
}

/// @func draw_reset_colour()
/// @desc Resets text colour to its defaults
function draw_reset_colour() {
	draw_set_colour(c_white);
}

/// @func make_colour_channels(red, green, blue)
/// @desc Generates a new colour given the RGB channels, each in a normalized range [0-1]
///
/// @param {number}  red  The red component of the colour
/// @param {number}  green  The green component of the colour
/// @param {number}  blue  The blue component of the colour
///
/// @returns {int}  The resulting colour
function make_colour_channels(_red, _green, _blue) {
	return make_color_rgb(_red * 255, _green * 255, _blue * 255);
}

/// @func multiply_colours(colour_1, colour_2)
/// @desc Generates a new colour by multiplying the channels of the two given colours
///
/// @param {int}  colour_1
/// @param {int}  colour_2
function multiply_colours(_col1, _col2) {
	return make_colour_channels(
		(colour_get_red(_col1) / 255) * (colour_get_red(_col2) / 255),
		(colour_get_green(_col1) / 255) * (colour_get_green(_col2) / 255),
		(colour_get_blue(_col1) / 255) * (colour_get_blue(_col2) / 255)
	);
}

#endregion

#region Fonts

/// @func draw_reset_font()
/// @desc Resets font used to the default
function draw_reset_font() {
	draw_set_font(global.font);
}

#endregion

#region Text Align

/// @func draw_reset_text_align()
/// @desc Resets text alginment to its defaults
function draw_reset_text_align() {
	draw_set_text_align(fa_left, fa_top);
}

/// @func draw_set_text_align(halign, valign)
/// @desc Sets the alignment of all future text draws
///
/// @param {horizontal_alignment}  halign  horizontal alignment
/// @param {vertical_alignment}  valign  vertical alignment
function draw_set_text_align(_halign, _valign) {
	draw_set_halign(_halign);
	draw_set_valign(_valign);
}

#endregion


#region American Versions (no u)

#macro color_normalize colour_normalize
#macro color_shift_hue colour_shift_hue
#macro draw_reset_color draw_reset_colour
#macro make_color_channels make_colour_channels
#macro multiply_colors multiply_colours

#endregion
