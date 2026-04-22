for(var i = 0, n = array_length(mon.screen);i<n;i++) { 
	draw_text(20, (i * 20) + 20,prettyPrint(mon.screen[i]));
}

draw_text(20, 100, "FS = " + string(window_get_fullscreen()));
draw_text(20, 120, "BFS = " + string(window_get_borderless_fullscreen()));
draw_text(20, 140, "Pos = " + string(window_get_x()) + " x " + string(window_get_y()));
draw_text(20, 160, "Tgt = " + string(mon.screen[activeScreen].working.left) + " x " + string(mon.screen[activeScreen].working.top));
draw_text(20, 180, "Act = " + string(activeScreen));
