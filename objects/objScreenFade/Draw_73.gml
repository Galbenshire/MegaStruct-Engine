var _gameView = game_view(),
	_viewX = _gameView.get_x(),
	_viewY = _gameView.get_y();

switch (fadeType) {
    case ScreenFadeType.ADD:
        var _alpha = (fadeStep > 0) ? clamp(round_to(fadeAlpha, fadeStep), 0, 1) : fadeAlpha,
            _col = merge_colour(c_black, fadeColour, _alpha);
        gpu_push_state();
        gpu_set_blendmode(bm_add);
        draw_rectangle_solid(_viewX, _viewY, GAME_WIDTH, GAME_HEIGHT, _col, 1);
        gpu_pop_state();
        break;
    
    case ScreenFadeType.SUBTRACT:
        var _alpha = (fadeStep > 0) ? clamp(round_to(fadeAlpha, fadeStep), 0, 1) : fadeAlpha,
            _col = merge_colour(c_black, fadeColour, _alpha);
        gpu_push_state();
        gpu_set_blendmode_ext(bm_src_alpha, bm_one); // For some reason, just `bm_subtract` doesn't get the results I'm looking for
        gpu_set_blendequation(bm_eq_subtract);
        draw_rectangle_solid(_viewX, _viewY, GAME_WIDTH, GAME_HEIGHT, _col, 1);
        gpu_pop_state();
        break;
    
    default: // ScreenFadeType.NORMAL
        if (fadeAlpha > 0) {
            var _alpha = (fadeStep > 0) ? round_to(fadeAlpha, fadeStep) : fadeAlpha;
            draw_rectangle_solid(_viewX, _viewY, GAME_WIDTH, GAME_HEIGHT, fadeColour, _alpha);
        }
        break;
}
