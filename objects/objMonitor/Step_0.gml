if(keyboard_check_pressed(vk_escape)) {
	game_end();
}

if(keyboard_check_pressed(vk_f1)) {
	game_end();
}

if(keyboard_check_pressed(vk_space)) {
	activeScreen++;
	if(activeScreen >= array_length(mon.screen)) {
		activeScreen = 0;
	}
	switchStage = 1;
}

if(switchStage > 0) {
	if((window_get_fullscreen() == true) && (switchStage == 1)) {
		window_set_fullscreen(false);
		switchStage = 2;
	}
	if((window_get_fullscreen() == false) && (switchStage == 2)) {
		window_set_showborder(false);
		window_set_position(mon.screen[activeScreen].working.left,mon.screen[activeScreen].working.top);
		switchStage = 3;
	}

	if((window_get_x() == mon.screen[activeScreen].working.left) && (window_get_y() == mon.screen[activeScreen].working.top) && (window_get_fullscreen() == false) && (switchStage == 3)) {
		var dw = mon.screen[activeScreen].box.width;
		var dh = mon.screen[activeScreen].box.height;
		surface_resize(application_surface, dw, dh);
		// window_enable_borderless_fullscreen(true);
		window_set_fullscreen(true);
		switchStage = 0;;
	}
}
