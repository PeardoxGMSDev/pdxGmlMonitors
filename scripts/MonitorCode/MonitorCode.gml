// Feather disable GM1041

// GMEX 4CC end of buffer data marker
#macro MAGIC $474D4558


enum MONITOR_DATA_BUFFER {
    SCREENINFOHEADER,
	SCREENINFOHEADERRESERVED,
    SCREENINFO,
    PHYSICALSCREEN,
    WINDOWCHROME,
    MONITORNAMEBUFFER,
	MONITORDEVICEBUFFER,
    RESOLUTIONHEADER,
    RESOLUTIONHEADERRESERVED,
    RESOLUTIONINFO,
    DISPLAYMODE

};

enum DPI_AWARENESS {
  DPI_AWARENESS_INVALID = -1,
  DPI_AWARENESS_UNAWARE = 0,
  DPI_AWARENESS_SYSTEM_AWARE = 1,
  DPI_AWARENESS_PER_MONITOR_AWARE = 2
};

function dll_timer() constructor {
    self.__timer = get_timer();
	
	static elapsed = function() {
		return get_timer() - self.__timer;
	}
}

function bsearch(_array, _value, _compare) {
    var _l = 0;
    var _r = array_length(_array) - 1;
    while(_l <= _r) {
        var _m = _l + (floor(_r - _l) div 2);
        if(_compare(_array[_m], _value) < 0) {
            _l = _m + 1;
        } else if(_compare(_array[_m], _value) > 0) {
            _r = _m - 1;
        } else {
            return _m;
        }
    }
    return -1;
}

function display_variant(_obj = undefined) constructor {
    self.freq = 0;
    self.bpp = 0;
    
    if(!is_undefined(_obj)) {
        self.freq = _obj.freq;
        self.bpp = _obj.bpp;
    }
}

function display_res(_obj = undefined) constructor {
    self.width = 0;
    self.height = 0;
    self.variants = array_create(0);
    
    if(!is_undefined(_obj)) {
        self.width = _obj.width;
        self.height = _obj.height;
    }
    
    static _variant_compare = function(_current, _next) { // current, next
        if(_current.freq < _next.freq) 
            return -1;
        if(_current.freq > _next.freq) 
            return 1;
        // Freq is equal, sort bpp
        if(_current.bpp < _next.bpp) 
            return -1;
        if(_current.bpp > _next.bpp) 
            return 1;
        // Freq + Bpp are equal
        return 0;
    }
    
    static add_variant = function(_obj) {
        var _next = array_length(self.variants);
        array_resize(self.variants, _next + 1);
        self.variants[_next] = new display_variant(_obj);
        if((_next > 0) && (_variant_compare(self.variants[_next-1], self.variants[_next]) > 0)) {
            array_sort(self.variants, _variant_compare);
        }
    }
}

function display_modes() constructor {
    self.res = array_create(0);
    self.tail = 0;
    self.sortCount = 0;

    static _resolution_compare = function(_current, _next) { // current, next
        if(_current.width < _next.width)
            return -1;
        if(_current.width > _next.width)  
            return 1;
        // Widths are equal so sort heights
        if(_current.height < _next.height)
            return -1;
        if(_current.height > _next.height)  
            return 1;
        // Width + Height are equal
        return 0;
    }
    
    static add = function(_obj) {
        var _this = bsearch(self.res, _obj, _resolution_compare);
        
        if(_this == -1) {
            var _next = array_length(self.res);
            self.tail = _next;
            array_resize(self.res, _next + 1);
            self.res[_next] = new display_res(_obj);
            self.res[_next].add_variant(_obj);
            // Does the array need sorting?
            if((_next > 0) && (_resolution_compare(self.res[_next-1], self.res[_next]) > 0)) {
                array_sort(self.res, _resolution_compare);
                self.sortCount++;
            }
            
        } else {
            self.res[_this].add_variant(_obj);
        }
    }
}

// Screen

function monitor_timer() constructor {
    self.__timer = get_timer();
	
	static elapsed = function() {
		return get_timer() - self.__timer;
	}
	
}

function monitor_box(_width, _height) constructor {
	self.width = _width;
	self.height = _height;
	
	static aspect = function() {
		if((self.height) == 0) {
			throw("Zero height window");
		}
		return (self.width) / real(self.height);
	}
}

function monitor_screenrect(_left, _top, _right, _bottom) constructor {
	self.left := _left;
	self.top := _top;
	self.right := _right;
	self.bottom := _bottom;
	
	static width = function() {
		return real(self.right - self.left);
	}
	
	static height = function() {
		return real(self.bottom - self.top);
	}
	
	static aspect = function() {
		if((self.bottom - self.top) == 0) {
			throw("Zero height window");
		}
		return (self.right - self.left) / real(self.bottom - self.top);
	}
}

function monitor_physical(_width, _height, _diagonal) : monitor_box(_width, _height) constructor {
	self.diagonal = _diagonal;

	// Diagonal screen size in inches
	static size = function() {
		return self.diagonal / 25.4;
	}
}

function monitor_screen() constructor {
	self.error    = 0;
	self.refresh  = 0;
	self.primary  = false;
	self.scaleFactor = -1;
	self.virtual  = undefined;
	self.working  = undefined;
	self.box      = undefined;
	self.physical = undefined;
	self.desc     = "";
    self.device   = "";
    self.modes = undefined;

	static override_physical = function(_diagonal_inches) {
		// Similar triangles so just scale
		var _factor = (_diagonal_inches * 25.4) / self.physical.diagonal;
		self.physical.diagonal = self.physical.diagonal * _factor;
		self.physical.width = self.physical.width * _factor;
		self.physical.height = self.physical.height * _factor;
	}
	
    static set_modes = function(_obj) {
        self.modes = _obj;
    }
    
	static set_description = function(_name) {
		self.desc    = _name;
	}
	
	static set_device = function(_name) {
		self.device  = _name;
	}
	
	static set_error = function(_error) {
		self.error    = _error;
	}
	
	static set_refresh = function(_refresh) {
		self.refresh  = real(_refresh);
	}
	
	static set_primary = function(_primary) {
		self.primary  = _primary;
	}

	static set_scaleFactor = function(_scale) {
		self.scaleFactor  = _scale;
	}

	static add_virtual = function(_left, _top, _right, _bottom) {
		self.virtual = new monitor_screenrect(_left, _top, _right, _bottom);
	}
	
	static add_working = function(_left, _top, _right, _bottom) {
		self.working = new monitor_screenrect(_left, _top, _right, _bottom);
	}
	
	static add_box = function(_width, _height) {
		self.box = new monitor_box(_width, _height);
	}
	
	static add_physical = function(_width, _height, _diagonal) {
		self.physical = new monitor_physical(_width, _height, _diagonal);
	}
	
	// DPI X
	static ppix = function() {
		return (self.virtual.width() / real(self.physical.width)) * 25.4;
	}

	// DPI Y	
	static ppiy = function() {
		return (self.virtual.height() / real(self.physical.height)) * 25.4;
	}

	// DPI
	static ppi = function() {
		return (self.ppix() + self.ppiy()) / 2.0;
	}

	static is_primary = function() {
		if(primary) {
			return true;
		} else {
			return false;
		}
	}
	
	static get_ui_scale = function() {
    	if(self.virtual.width() == 0) {
    		return NaN;
    	} else {
    		return round((self.box.width / real(self.virtual.width())) * 100) / 100;
    	}
    }
    
}

function monitor_info() constructor {
	self.fallback = true;
	self.screen = [];
	self.count = 0;
	self.active = 0;
	self.preambleTime = undefined;
	self.dllTime = undefined;
	self.callTime = undefined;
	self.dpi_aware = 0;
	
		
	static add_screen = function() {
		var _screen = new monitor_screen();
		var _screen_index = self.count;
		array_resize(self.screen, _screen_index + 1);
		self.screen[_screen_index] = _screen;
		self.count++;
		return _screen;
	}

}


function monitor_read_screen_data() {
	var _t = new dll_timer();
	var _inf = false;
	var _screen_info_buf_size = monitor_ext_get_buffer_size(MONITOR_DATA_BUFFER.SCREENINFO);
	var _screen_info_header_size = monitor_ext_get_buffer_size(MONITOR_DATA_BUFFER.SCREENINFOHEADER);
	var _screen_info_header_skip = monitor_ext_get_buffer_size(MONITOR_DATA_BUFFER.SCREENINFOHEADERRESERVED);
	var _screen_info_physical_size = monitor_ext_get_buffer_size(MONITOR_DATA_BUFFER.PHYSICALSCREEN);
	var _screen_info_physical_name = monitor_ext_get_buffer_size(MONITOR_DATA_BUFFER.MONITORNAMEBUFFER);
	if(_screen_info_buf_size > 0) {
		var _buf = buffer_create(_screen_info_buf_size, buffer_fixed, 1);
		try {
			var _page = 0;
			var _dll = 0;
			var _preamble  = _t.elapsed();
			var _haveMore = false;
			var _a1, _a2, _a3, _a4;
			
			do {
				if(monitor_ext_get_screen_info_paged(string(buffer_get_address(_buf)), _page) == 0) {
					_dll = _dll + (_t.elapsed() - _preamble);
					if(buffer_peek(_buf, _screen_info_buf_size - 4, buffer_u32) != MAGIC) {
						throw("Magic didn't match");
					}  else {
						// Seek start of buffer as we're reusing it
						buffer_seek(_buf, buffer_seek_start, 0);
						// Process buffer
						var _count        = buffer_read(_buf, buffer_s32);
						var _macCount     = buffer_read(_buf, buffer_s32);
						var _fromScreen   = buffer_read(_buf, buffer_s32);
						var _pageNum      = buffer_read(_buf, buffer_s32);
						var _autoHide     = buffer_read(_buf, buffer_s32);
						_haveMore         = buffer_read(_buf, buffer_s32);
						var _versionMajor = buffer_read(_buf, buffer_s32);
						var _versionMinor = buffer_read(_buf, buffer_s32);
						var _versionBuild = buffer_read(_buf, buffer_s32);
						buffer_seek(_buf, buffer_seek_relative, _screen_info_header_skip);
						var _bpos = buffer_tell(_buf);
						if(_bpos != _screen_info_header_size) {
							_haveMore = 0;
							throw("Wrong buffer position");
						} else {
							// Only construct data if we have some screens and construct as late as possible
							if((_inf == false) && (_count > 0)) {
								_inf = new monitor_info();
							}
							_inf.dllTime = _dll;
							_inf.preambleTime = _preamble;
							_inf.autoHide = _autoHide;
							for(var _i = 0; _i < _count; _i++) {
								buffer_seek(_buf, buffer_seek_start, _screen_info_header_size + (_screen_info_physical_size * _i));
								var _scr = _inf.add_screen();
								_scr.set_error(buffer_read(_buf, buffer_s32));
								_scr.set_refresh(buffer_read(_buf, buffer_s32));
								_scr.set_primary(buffer_read(_buf, buffer_s32));
								_scr.set_scaleFactor(buffer_read(_buf, buffer_s32));
								_a1 = buffer_read(_buf, buffer_s32);
								_a2 = buffer_read(_buf, buffer_s32);
								_scr.add_box(_a1, _a2);
								_a1 = buffer_read(_buf, buffer_s32);
								_a2 = buffer_read(_buf, buffer_s32);
								_a3 = buffer_read(_buf, buffer_s32);
								_a4 = buffer_read(_buf, buffer_s32);
								_scr.add_virtual(_a1, _a2, _a3, _a4);
								_a1 = buffer_read(_buf, buffer_s32);
								_a2 = buffer_read(_buf, buffer_s32);
								_a3 = buffer_read(_buf, buffer_s32);
								_a4 = buffer_read(_buf, buffer_s32);
								_scr.add_working(_a1, _a2, _a3, _a4);
								_a1 = buffer_read(_buf, buffer_s32);
								_a2 = buffer_read(_buf, buffer_s32);
								_a3 = buffer_read(_buf, buffer_s32);
								_scr.add_physical(_a1, _a2, _a3);
                                // The following are fixed length but GML has no way to read this easily so save the buffer pos
                                _bpos = buffer_tell(_buf);
								_scr.set_description(buffer_read(_buf, buffer_string));
								buffer_seek(_buf, buffer_seek_start, _bpos + _screen_info_physical_name);
								_scr.set_device(buffer_read(_buf, buffer_string));
                               //  _scr.set_modes(__rezol_read_resolution_data(_scr.device));
							}
						}
						_page++;
					}
				} else {
					throw("DLL call didn't work");
				}
			} until(!_haveMore);
		} finally {
			buffer_delete(_buf);
			if(_inf) {
				_inf.dpi_aware = monitor_ext_get_dpi_awareness();
				_inf.fallback = false;
//				_inf.start();
	    		_inf.callTime = _t.elapsed();
			}
		}
	}
	return _inf;
}

monitors = monitor_read_screen_data();

function prettyPrint(obj, depth) {
	var txt = "";
	
	txt = string(obj);
	
	return txt;
}