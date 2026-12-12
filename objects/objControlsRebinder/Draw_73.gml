var _panelX = x - panelWidth * 0.5,
    _panelY = y - panelHeight * 0.5;
draw_sprite_stretched_ext(sprite_index, 0, _panelX + 3, _panelY + 3, panelWidth, panelHeight, c_black, image_alpha);
draw_sprite_stretched(sprite_index, 0, _panelX, _panelY, panelWidth, panelHeight);

draw_set_text_align(fa_center, fa_middle);
if (errorTimer <= 0)
    draw_text(x, y, inputRequestText);
else
    draw_text_colour(x, y, errorMessage, $0010A8, $0010A8, $0010A8, $0010A8, 1);

draw_set_text_align(fa_right, fa_top);
draw_text(x + 76, y + 16, delText);
draw_keyboard_key(vk_delete,  x + 76 - delTextWidth - 10, y + 16);

draw_reset_text_align();
