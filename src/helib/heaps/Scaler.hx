package helib.heaps;

/**
	Viewport scaling helpers.
**/
class Scaler {
	public static dynamic function getViewportWidth():Int {
		return hxd.Window.getInstance().width;
	}

	public static dynamic function getViewportHeight():Int {
		return hxd.Window.getInstance().height;
	}

	public static function bestFit_f(widPx:Float, ?heiPx:Float, ?contextWid:Float, ?contextHei:Float, allowBelowOne:Bool = false):Float {
		var cw = contextWid == null ? getViewportWidth() : contextWid;
		var ch = contextHei == null ? getViewportHeight() : contextHei;

		if (heiPx == null)
			heiPx = widPx;

		if (widPx <= 0 || heiPx <= 0)
			return 1;

		var s = Math.min(cw / widPx, ch / heiPx);

		return allowBelowOne ? s : Math.max(1, s);
	}

	public static function bestFit_i(widPx:Float, ?heiPx:Float, ?contextWid:Float, ?contextHei:Float, allowBelowOne:Bool = false):Int {
		return Std.int(bestFit_f(widPx, heiPx, contextWid, contextHei, allowBelowOne));
	}

	public static function bestFit_smart(widPx:Float, ?heiPx:Float, ?contextWid:Float, ?contextHei:Float, integerIfBelow:Int = 3,
			allowBelowOne:Bool = false):Float {
		var s = bestFit_f(widPx, heiPx, contextWid, contextHei, allowBelowOne);

		return s >= integerIfBelow ? Std.int(s) : s;
	}

	public static inline function bestFitAspectRatioWid_i(widPx:Float, aspectRatio:Float, ?contextWid:Float, ?contextHei:Float):Int {
		return bestFit_i(widPx, widPx / aspectRatio, contextWid, contextHei);
	}

	public static inline function bestFitAspectRatioHei_i(heiPx:Float, aspectRatio:Float, ?contextWid:Float, ?contextHei:Float):Int {
		return bestFit_i(heiPx * aspectRatio, heiPx, contextWid, contextHei);
	}

	public static function fill_f(widPx:Float, ?heiPx:Float, ?contextWid:Float, ?contextHei:Float, integerScale:Bool = true):Float {
		var cw = contextWid == null ? getViewportWidth() : contextWid;
		var ch = contextHei == null ? getViewportHeight() : contextHei;

		if (heiPx == null)
			heiPx = widPx;

		if (widPx <= 0 || heiPx <= 0)
			return 1;

		var s = Math.max(cw / widPx, ch / heiPx);

		return integerScale ? Math.ceil(s) : s;
	}
}
