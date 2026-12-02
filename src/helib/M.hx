package helib;

/**
	Math helpers and constants.
**/
class M {
	public static inline var PI:Float = 3.141592653589793;
	public static inline var PI2:Float = 6.283185307179586;
	public static inline var PIHALF:Float = 1.5707963267948966;
	public static inline var A45:Float = 0.785398163397448;
	public static inline var A90:Float = PIHALF;
	public static inline var A180:Float = PI;
	public static inline var A360:Float = PI2;
	public static inline var EPS:Float = 1e-6;
	public static inline var SQRT2:Float = 1.414213562373095;
	public static inline var RAD_DEG:Float = 180 / PI;
	public static inline var DEG_RAD:Float = PI / 180;

	public static inline function toRad(deg:Float):Float
		return deg * DEG_RAD;

	public static inline function toDeg(rad:Float):Float
		return rad * RAD_DEG;

	public static inline function imin(x:Int, y:Int):Int
		return x < y ? x : y;

	public static inline function imax(x:Int, y:Int):Int
		return x > y ? x : y;

	public static inline function iabs(x:Int):Int
		return x < 0 ? -x : x;

	public static inline function iclamp(x:Int, min:Int, max:Int):Int
		return x < min ? min : (x > max ? max : x);

	public static inline function iclampSym(x:Int, i:Int):Int
		return x < -i ? -i : (x > i ? i : x);

	public static inline function wrap(x:Int, min:Int, max:Int):Int {
		var lo = min < max ? min : max;
		var hi = min < max ? max : min;
		var range = hi - lo + 1;

		return lo + ((x - lo) % range + range) % range;
	}

	public static inline function fmin(x:Float, y:Float):Float
		return x < y ? x : y;

	public static inline function fmax(x:Float, y:Float):Float
		return x > y ? x : y;

	public static inline function fabs(x:Float):Float
		return x < 0 ? -x : x;

	public static inline function fclamp(x:Float, min:Float, max:Float):Float
		return x < min ? min : (x > max ? max : x);

	public static inline function fclampSym(x:Float, i:Float):Float
		return x < -i ? -i : (x > i ? i : x);

	public static inline function fwrap(value:Float, lower:Float, upper:Float):Float {
		var span = upper - lower;
		if (span == 0)
			return lower;

		return value - Math.floor((value - lower) / span) * span;
	}

	public static inline function sign(x:Float):Int
		return x > 0 ? 1 : (x < 0 ? -1 : 0);

	public static inline function fsgn(x:Float):Int
		return sign(x);

	public static inline function signEq(x:Float, y:Float):Bool
		return x * y >= 0;

	public static inline function feqSgn(x:Float, y:Float):Bool
		return signEq(x, y);

	public static inline function isEven(x:Int):Bool
		return (x & 1) == 0;

	public static inline function isPow2(x:Int):Bool
		return x > 0 && (x & (x - 1)) == 0;

	public static function nearestPow2(x:Int):Int {
		if (x <= 1)
			return 1;

		return Std.int(Math.pow(2, Math.round(Math.log(x) / Math.log(2))));
	}

	public static function nextPow2(x:Int):Int {
		if (x <= 1)
			return 1;

		var t = x - 1;
		t |= t >> 1;
		t |= t >> 2;
		t |= t >> 4;
		t |= t >> 8;
		t |= t >> 16;

		return t + 1;
	}

	public static inline function lerp(from:Float, to:Float, t:Float):Float
		return from + (to - from) * t;

	public static inline function lerpTmod(from:Float, to:Float, t:Float, tmod:Float):Float
		return lerp(from, to, fmin(t * tmod, 1));

	public static function slerp(a:Float, b:Float, t:Float):Float {
		var c1 = Math.sin(a * 0.5);
		var r1 = Math.cos(a * 0.5);
		var c2 = Math.sin(b * 0.5);
		var r2 = Math.cos(b * 0.5);
		var c = r1 * r2 + c1 * c2;
		var s0 = 1 - t;
		var s1 = t;

		if (c < 0) {
			if (1 + c > EPS) {
				var o = Math.acos(-c);
				var s = Math.sin(o);

				s0 = Math.sin((1 - t) * o) / s;
				s1 = Math.sin(t * o) / s;
			}

			return Math.atan2(s0 * c1 - s1 * c2, s0 * r1 - s1 * r2) * 2;
		}

		if (1 - c > EPS) {
			var o = Math.acos(c);
			var s = Math.sin(o);

			s0 = Math.sin((1 - t) * o) / s;
			s1 = Math.sin(t * o) / s;
		}
		return Math.atan2(s0 * c1 + s1 * c2, s0 * r1 + s1 * r2) * 2;
	}

	public static inline function round(x:Float):Int
		return Math.round(x);

	public static inline function floor(x:Float):Int
		return Std.int(Math.floor(x));

	public static inline function ceil(x:Float):Int
		return Std.int(Math.ceil(x));

	public static inline function decimals(x:Float):Float
		return x - Math.floor(x);

	public static function roundTo(x:Float, digits:Int):Float {
		var p = Math.pow(10, digits);
		return Math.round(x * p) / p;
	}

	public static inline function invSqrt(x:Float):Float
		return 1 / Math.sqrt(x);

	public static inline function cmpAbs(x:Float, y:Float, eps:Float):Bool
		return fabs(x - y) <= eps;

	public static inline function cmpZero(x:Float, eps:Float):Bool
		return fabs(x) <= eps;

	public static inline function inRange(x:Float, min:Float, max:Float):Bool
		return x >= min && x <= max;
}
