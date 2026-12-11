enum ScreenFadeType {
	NORMAL,
	SUBTRACT,
	ADD
}

owner = noone;
pauseMask = 0;

fadeType = ScreenFadeType.NORMAL;
fadeAlpha = 0;
fadeColour = c_black;
fadeStep = 0.2;

phase = -1;
phaseTimer = 0;

fadeOutDuration = 15;
fadeHoldDuration = 3;
fadeInDuration = 15;

onFadeOutStart = undefined;
onFadeOutEnd = undefined;
onFadeInStart = undefined;
onFadeInEnd = undefined;

event_user(0); // Method Init