illegalKeys = [
    vk_f1,
    vk_f2,
    vk_f3,
    vk_f4,
    vk_f5,
    vk_f6,
    vk_f7,
    vk_f8,
    vk_f9,
    vk_f10,
    vk_f11,
    vk_f12,
    vk_delete,
    vk_escape,
    vk_printscreen,
    vk_alt,
    vk_nokey,
    vk_anykey
];

errorMessage = "";
errorTimer = 0;

controllerID = objSystem.input.reader.controller;

panelWidth = 182;
panelHeight = 72;

delText = ":SKIP";
delTextWidth = string_width(delText);

inputRequestText = string("PRESS {0} FOR {1}", isBindingKeyboard ? "KEY" : "BUTTON", bindName);

play_sfx(sfxPause);