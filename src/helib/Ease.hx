package helib;

/**
	Easing curves for t in 0..1.
**/
class Ease {
	static var curves:Map<String, Float->Float>;

	public static function get(name:String):Float->Float {
		if (curves == null)
			register();

		if (name == null)
			return linear;

		var f = curves.get(name);
		return f == null ? linear : f;
	}

	public static function set(name:String, f:Float->Float):Void {
		if (curves == null)
			register();

		curves.set(name, f);
	}

	static function register():Void {
		curves = new Map();
		curves.set("linear", linear);
		curves.set("easeIn", inCubic);
		curves.set("easeOut", outCubic);
		curves.set("easeInOut", inOutCubic);
		curves.set("inQuad", inQuad);
		curves.set("outQuad", outQuad);
		curves.set("inOutQuad", inOutQuad);
		curves.set("inCubic", inCubic);
		curves.set("outCubic", outCubic);
		curves.set("inOutCubic", inOutCubic);
		curves.set("inBack", inBack);
		curves.set("outBack", outBack);
		curves.set("inOutBack", inOutBack);
		curves.set("easeInBack", inBack);
		curves.set("easeOutBack", outBack);
		curves.set("easeInOutBack", inOutBack);
		curves.set("inElastic", inElastic);
		curves.set("outElastic", outElastic);
		curves.set("inOutElastic", inOutElastic);
		curves.set("easeInElastic", inElastic);
		curves.set("easeOutElastic", outElastic);
		curves.set("easeInOutElastic", inOutElastic);
		curves.set("inBounce", inBounce);
		curves.set("outBounce", outBounce);
		curves.set("inOutBounce", inOutBounce);
		curves.set("easeInBounce", inBounce);
		curves.set("easeOutBounce", outBounce);
		curves.set("easeInOutBounce", inOutBounce);
	}

	public static inline function linear(t:Float):Float
		return t;

	public static inline function inQuad(t:Float):Float
		return t * t;

	public static inline function outQuad(t:Float):Float
		return t * (2 - t);

	public static inline function inOutQuad(t:Float):Float
		return t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t;

	public static inline function inCubic(t:Float):Float
		return t * t * t;

	public static inline function outCubic(t:Float):Float {
		var u = t - 1;

		return u * u * u + 1;
	}

	public static inline function inOutCubic(t:Float):Float
		return t < 0.5 ? 4 * t * t * t : 1 + 4 * (t - 1) * (t - 1) * (t - 1);

	public static inline function inBack(t:Float):Float {
		var s = 1.70158;

		return t * t * ((s + 1) * t - s);
	}

	public static inline function outBack(t:Float):Float {
		var s = 1.70158;
		var u = t - 1;

		return u * u * ((s + 1) * u + s) + 1;
	}

	public static inline function inOutBack(t:Float):Float {
		var s = 1.70158 * 1.525;
		var u = t * 2;

		return t < 0.5 ? (u * u * ((s + 1) * u - s)) / 2 : ((u - 2) * (u - 2) * ((s + 1) * (u - 2) + s) + 2) / 2;
	}

	public static function inElastic(t:Float):Float {
		if (t == 0 || t == 1)
			return t;

		var p = 0.3;

		return -Math.pow(2, 10 * (t - 1)) * Math.sin((t - 1 - p / 4) * (2 * Math.PI) / p);
	}

	public static function outElastic(t:Float):Float {
		if (t == 0 || t == 1)
			return t;

		var p = 0.3;

		return Math.pow(2, -10 * t) * Math.sin((t - p / 4) * (2 * Math.PI) / p) + 1;
	}

	public static function inOutElastic(t:Float):Float {
		if (t == 0 || t == 1)
			return t;

		var p = 0.3;

		if (t < 0.5)
			return -0.5 * Math.pow(2, 20 * t - 10) * Math.sin((20 * t - 11.125) * (2 * Math.PI) / p);

		return 0.5 * Math.pow(2, -20 * t + 10) * Math.sin((20 * t - 11.125) * (2 * Math.PI) / p) + 1;
	}

	public static function outBounce(t:Float):Float {
		var n = 7.5625;
		var d = 2.75;

		if (t < 1 / d)
			return n * t * t;

		if (t < 2 / d) {
			t -= 1.5 / d;

			return n * t * t + 0.75;
		}

		if (t < 2.5 / d) {
			t -= 2.25 / d;

			return n * t * t + 0.9375;
		}

		t -= 2.625 / d;

		return n * t * t + 0.984375;
	}

	public static inline function inBounce(t:Float):Float
		return 1 - outBounce(1 - t);

	public static inline function inOutBounce(t:Float):Float
		return t < 0.5 ? inBounce(t * 2) * 0.5 : outBounce(t * 2 - 1) * 0.5 + 0.5;
}
