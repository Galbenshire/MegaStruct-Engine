bgY += bgSpeed * global.gameTimeScale.integer;
dPadTimer += (1/30) * global.gameTimeScale.integer;

if (dPadTimer >= 1) {
	dPadTimer -= 1;
	dPadSequenceIndex = modf(dPadSequenceIndex + 1, array_length(dPadSequence));
	dPadChar.inputType = dPadSequence[dPadSequenceIndex];
}

if (is_screen_fading())
    exit;

var _prevPhase = phase;

switch (phase) {
    case 0: // Standard Menu Stuff
        menu.update();
        break;
    
    case 10: // Fade out current menu
        image_alpha = round_to(1 - (phaseTimer / crossFadeDuration), 0.1);
        if (phaseTimer >= crossFadeDuration) {
            menu.pass_submenu_focus(menu.nextSubmenu);
            phase++;
        }
        break;
    
    case 11: // Fade in new menu
        image_alpha = round_to((phaseTimer / crossFadeDuration), 0.1);
        if (phaseTimer >= crossFadeDuration)
            phase = 0;
        break;
    
    case 20: // Rebinding input
        fgAlpha = min(fgAlpha + 0.04, 0.75);
        if (!instance_exists(objControlsRebinder))
            phase++;
        break;
    
    case 21: // Remove the fade before continuing
        fgAlpha = max(fgAlpha - 0.1, 0);
        if (fgAlpha <= 0)
            phase = 0;
        break;
}

phaseTimer = (phaseTimer + 1) * (phase == _prevPhase);