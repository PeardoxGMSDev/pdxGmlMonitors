
var dw = display_get_width();
var dh = display_get_height();
surface_resize(application_surface, dw, dh);
window_set_showborder(false);
window_set_position(0,0);
window_enable_borderless_fullscreen(true);
window_set_fullscreen(true);
