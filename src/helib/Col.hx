package helib;

/**
	Color abstract over a packed 0xAARRGGBB integer.
**/
abstract Col(Int) from Int to Int {
	public inline function new(v:Int)
		this = v;

	public static inline function fromInt(c:Int):Col
		return new Col(c);

	public static inline function fromFloat(c:Float):Col
		return new Col(Std.int(c));

	public static inline function fromRGBi(r:Int, g:Int, b:Int, a:Int = 0):Col
		return new Col((a & 0xFF) << 24 | (r & 0xFF) << 16 | (g & 0xFF) << 8 | (b & 0xFF));

	public static inline function fromRGBf(r:Float, g:Float, b:Float, a:Float = 0):Col
		return fromRGBi(M.round(r * 255), M.round(g * 255), M.round(b * 255), M.round(a * 255));

	public static function fromHsl(h:Float, s:Float, l:Float):Col {
		if (s == 0)
			return gray(l);

		h *= 6;

		var i = M.floor(h);
		var c1 = l * (1 - s);
		var c2 = l * (1 - s * (h - i));
		var c3 = l * (1 - s * (1 - (h - i)));

		if (i == 0 || i == 6)
			return fromRGBf(l, c3, c1);

		if (i == 1)
			return fromRGBf(c2, l, c1);

		if (i == 2)
			return fromRGBf(c1, l, c3);

		if (i == 3)
			return fromRGBf(c1, c2, l);

		if (i == 4)
			return fromRGBf(c3, c1, l);

		return fromRGBf(l, c1, c2);
	}

	public static inline function gray(v:Float):Col
		return fromRGBf(v, v, v);

	static inline function preset(rgb:Int, withAlpha:Bool):Col
		return withAlpha ? new Col(0xFF000000 | rgb) : new Col(rgb);

	public static inline function white(withAlpha:Bool = false):Col
		return preset(0xFFFFFF, withAlpha);

	public static inline function black(withAlpha:Bool = false):Col
		return preset(0x000000, withAlpha);

	public static inline function midGray(withAlpha:Bool = false):Col
		return preset(0x808080, withAlpha);

	public static inline function coldLightGray(withAlpha:Bool = false):Col
		return preset(0xADB4CC, withAlpha);

	public static inline function coldMidGray(withAlpha:Bool = false):Col
		return preset(0x6A6E80, withAlpha);

	public static inline function coldDarkGray(withAlpha:Bool = false):Col
		return preset(0x3E414D, withAlpha);

	public static inline function warmLightGray(withAlpha:Bool = false):Col
		return preset(0xCABCAB, withAlpha);

	public static inline function warmMidGray(withAlpha:Bool = false):Col
		return preset(0x807A73, withAlpha);

	public static inline function warmDarkGray(withAlpha:Bool = false):Col
		return preset(0x3D3934, withAlpha);

	public static inline function red(withAlpha:Bool = false):Col
		return preset(0xFF0000, withAlpha);

	public static inline function green(withAlpha:Bool = false):Col
		return preset(0x00FF00, withAlpha);

	public static inline function blue(withAlpha:Bool = false):Col
		return preset(0x0000FF, withAlpha);

	public static inline function pink(withAlpha:Bool = false):Col
		return preset(0xFF00FF, withAlpha);

	public static inline function yellow(withAlpha:Bool = false):Col
		return preset(0xFFCC00, withAlpha);

	public static inline function lime(withAlpha:Bool = false):Col
		return preset(0xCAFF00, withAlpha);

	public static inline function orange(withAlpha:Bool = false):Col
		return preset(0xFF8800, withAlpha);

	public static inline function cyan(withAlpha:Bool = false):Col
		return preset(0x00D2FF, withAlpha);

	static function hexVal(c:String):Int {
		var v = Std.parseInt("0x" + c);

		return v == null ? 0 : v;
	}

	public static function parseHex(hex:String):Col {
		var s = hex;
		if (s.length > 0 && s.charAt(0) == "#")
			s = s.substr(1);

		var l = s.length;
		if (l == 1) {
			var v = hexVal(s) * 17;

			return fromRGBi(v, v, v);
		}

		if (l == 3)
			return fromRGBi(hexVal(s.substr(0, 1)) * 17, hexVal(s.substr(1, 1)) * 17, hexVal(s.substr(2, 1)) * 17);

		if (l == 4)
			return fromRGBi(hexVal(s.substr(1, 1)) * 17, hexVal(s.substr(2, 1)) * 17, hexVal(s.substr(3, 1)) * 17, hexVal(s.substr(0, 1)) * 17);

		if (l == 6 || l == 8) {
			var v = Std.parseInt("0x" + s);

			return new Col(v == null ? 0 : v);
		}

		return new Col(0);
	}

	public inline function toInt():Int
		return this;

	public inline function toHex():String
		return "#" + StringTools.hex(this & 0xFFFFFF, 6);

	public inline function toCssRgba():String
		return 'rgba(${ri},${gi},${bi},${af})';

	public inline function withAlpha(a:Float):Col
		return new Col((M.round(a * 255) & 0xFF) << 24 | (this & 0xFFFFFF));

	public inline function withoutAlpha():Col
		return new Col(this & 0xFFFFFF);

	public static inline function getAlphaf(c:Col):Float
		return c.af;

	public static function mix(a:Col, b:Col, t:Float):Col {
		var f = M.fclamp(t, 0, 1);

		return fromRGBi(M.round(M.lerp(a.ri, b.ri, f)), M.round(M.lerp(a.gi, b.gi, f)), M.round(M.lerp(a.bi, b.bi, f)), a.ai);
	}

	public inline function darken(f:Float):Col
		return Col.mix(this, Col.black(), f);

	public inline function lighten(f:Float):Col
		return Col.mix(this, Col.white(), f);

	public var ri(get, set):Int;

	inline function get_ri()
		return (this >> 16) & 0xFF;

	inline function set_ri(v:Int):Int {
		this = fromRGBi(v, gi, bi, ai);

		return v;
	}

	public var gi(get, set):Int;

	inline function get_gi()
		return (this >> 8) & 0xFF;

	inline function set_gi(v:Int):Int {
		this = fromRGBi(ri, v, bi, ai);

		return v;
	}

	public var bi(get, set):Int;

	inline function get_bi()
		return this & 0xFF;

	inline function set_bi(v:Int):Int {
		this = fromRGBi(ri, gi, v, ai);

		return v;
	}

	public var ai(get, set):Int;

	inline function get_ai()
		return (this >> 24) & 0xFF;

	inline function set_ai(v:Int):Int {
		this = fromRGBi(ri, gi, bi, v);

		return v;
	}

	public var rf(get, set):Float;

	inline function get_rf()
		return ri / 255;

	inline function set_rf(v:Float):Float {
		this = fromRGBf(v, gf, bf, af);

		return v;
	}

	public var gf(get, set):Float;

	inline function get_gf()
		return gi / 255;

	inline function set_gf(v:Float):Float {
		this = fromRGBf(rf, v, bf, af);

		return v;
	}

	public var bf(get, set):Float;

	inline function get_bf()
		return bi / 255;

	inline function set_bf(v:Float):Float {
		this = fromRGBf(rf, gf, v, af);

		return v;
	}

	public var af(get, set):Float;

	inline function get_af()
		return ai / 255;

	inline function set_af(v:Float):Float {
		this = fromRGBf(rf, gf, bf, v);

		return v;
	}
}
