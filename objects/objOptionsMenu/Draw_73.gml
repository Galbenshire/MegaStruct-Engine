draw_sprite_tiled(bgOptionsMenu, 0, 0, bgY);
guiTemplate.draw(x, y);

draw_set_alpha(image_alpha);
draw_set_text_align(fa_center, fa_top);

draw_text(x + guiPositionHeader[Vector2.x], y + guiPositionHeader[Vector2.y], menu.currentSubmenu.header);
menu.currentSubmenu.render(x + guiPositionBody[Vector2.x], y + guiPositionBody[Vector2.y]);

draw_reset_text_align();
draw_reset_colour();
draw_set_alpha(1);

controlsText.draw(x + controlsPosition[Vector2.x], y + controlsPosition[Vector2.y]);

if (fgAlpha > 0)
	draw_rectangle_solid(x, y, GAME_WIDTH, GAME_HEIGHT, c_black, fgAlpha);