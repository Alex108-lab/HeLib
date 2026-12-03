package helib;

import haxe.macro.Expr;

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

	public static inline function notZero(v:Float, ifZero:Float = 0.000001):Float
		return v == 0 ? ifZero : v;

	public static inline function eqSgn(x:Int, y:Int):Bool
		return (x < 0) == (y < 0);

	public static function gcd(x:Int, y:Int):Int {
		var a = iabs(x);
		var b = iabs(y);

		while (b != 0) {
			var r = a % b;
			a = b;
			b = r;
		}

		return a;
	}

	public static function exp(base:Int, power:Int):Int {
		if (power <= 0)
			return 1;

		var b = base;
		var result = 1;

		while (power > 0) {
			if ((power & 1) != 0)
				result *= b;

			power >>= 1;

			if (power > 0)
				b *= b;
		}

		return result;
	}

	public static inline function ofBool(x:Bool):Int
		return x ? 1 : 0;

	public static inline function nullDefault<T>(v:Null<T>, fallback:T):T
		return v == null ? fallback : v;

	public static inline function isValidNumber(v:Null<Float>):Bool
		return v != null && !Math.isNaN(v) && Math.isFinite(v);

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

	public static inline function posMod(i:Int, m:Int):Int {
		if (m == 0)
			return 0;

		var r = i % m;

		return r < 0 ? r + iabs(m) : r;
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

	public static inline function subRatio(r:Float, min:Float, max:Float):Float
		return max == min ? 0 : fclamp((r - min) / (max - min), 0, 1);

	public static inline function snapValue(v:Float, snapInterval:Float):Float
		return snapInterval == 0 ? v : round(v / snapInterval) * snapInterval;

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

	public static function pretty(v:Float, precision:Int = 2):Float {
		if (precision <= 0)
			return round(v);

		var p = Math.pow(10, precision);

		return Math.round(v * p) / p;
	}

	public static inline function invSqrt(x:Float):Float
		return 1 / Math.sqrt(x);

	public static inline function cmpAbs(x:Float, y:Float, eps:Float):Bool
		return fabs(x - y) <= eps;

	public static inline function cmpZero(x:Float, eps:Float):Bool
		return fabs(x) <= eps;

	public static inline function inRange(x:Float, min:Float, max:Float):Bool
		return x >= min && x <= max;

	public static inline function distSqr(ax:Float, ay:Float, bx:Float, by:Float):Float {
		var dx = ax - bx;
		var dy = ay - by;

		return dx * dx + dy * dy;
	}

	public static inline function idistSqr(ax:Int, ay:Int, bx:Int, by:Int):Int {
		var dx = ax - bx;
		var dy = ay - by;

		return dx * dx + dy * dy;
	}

	public static inline function dist(ax:Float, ay:Float, bx:Float, by:Float):Float
		return Math.sqrt(distSqr(ax, ay, bx, by));

	public static inline function distSegment(x:Float, y:Float, ax:Float, ay:Float, bx:Float, by:Float):Float
		return Math.sqrt(distSegmentSqr(x, y, ax, ay, bx, by));

	public static inline function distSegmentSqr(x:Float, y:Float, ax:Float, ay:Float, bx:Float, by:Float):Float {
		var dx = bx - ax;
		var dy = by - ay;
		var lenSqr = dx * dx + dy * dy;

		if (lenSqr <= EPS)
			return distSqr(x, y, ax, ay);

		var t = fclamp(((x - ax) * dx + (y - ay) * dy) / lenSqr, 0, 1);

		return distSqr(x, y, ax + t * dx, ay + t * dy);
	}

	public static inline function angTo(fx:Float, fy:Float, tx:Float, ty:Float):Float
		return Math.atan2(ty - fy, tx - fx);

	public static inline function normalizeDeg(a:Float):Float {
		a %= 360;

		if (a > 180)
			a -= 360;

		if (a < -180)
			a += 360;

		return a;
	}

	public static inline function normalizeRad(a:Float):Float {
		a %= PI2;

		if (a > PI)
			a -= PI2;

		if (a < -PI)
			a += PI2;

		return a;
	}

	public static inline function degSubstract(a:Float, b:Float):Float
		return normalizeDeg(normalizeDeg(a) - normalizeDeg(b));

	public static inline function degDistance(a:Float, b:Float):Float
		return fabs(degSubstract(a, b));

	public static inline function radSubstract(a:Float, b:Float):Float
		return normalizeRad(normalizeRad(a) - normalizeRad(b));

	public static inline function radDistance(a:Float, b:Float):Float
		return fabs(radSubstract(a, b));

	public static function radClamp(a:Float, refAng:Float, maxDelta:Float):Float {
		var d = radSubstract(a, refAng);

		if (d > maxDelta)
			return refAng + maxDelta;

		if (d < -maxDelta)
			return refAng - maxDelta;

		return a;
	}

	public static inline function radCloseTo(curAng:Float, target:Float, maxAngDist:Float):Bool
		return radDistance(curAng, target) <= fabs(maxAngDist);

	public static inline function wrapTo(n:Float, mod:Float):Float {
		var m = fabs(mod);

		if (m == 0)
			return n;

		return fwrap(n + m, 0, m * 2) - m;
	}

	public static inline function wrapToPi(x:Float):Float
		return normalizeRad(x);

	public static inline function frand(?rnd:Void->Float):Float
		return rnd == null ? Math.random() : rnd();

	public static inline function frandRange(min:Float, max:Float, ?rnd:Void->Float):Float
		return min + (max - min) * frand(rnd);

	public static inline function frandRangeSym(range:Float, ?rnd:Void->Float):Float
		return frandRange(-range, range, rnd);

	public static inline function rand(max:Int = 0x7FFFFFFF, ?rnd:Void->Float):Int
		return max <= 0 ? 0 : Std.int(frand(rnd) * max);

	public static inline function randRange(min:Int, max:Int, ?rnd:Void->Float):Int {
		var lo = imin(min, max);
		var hi = imax(min, max);

		return lo + Std.int(frand(rnd) * (hi - lo + 1));
	}

	public static inline function randRangeSym(range:Int, ?rnd:Void->Float):Int
		return randRange(-range, range, rnd);

	public static inline function randSeedCoords(seed:Int, x:Int, y:Int, max:Int):Int {
		if (max <= 0)
			return 0;

		var h = seed + x * 374761393 + y * 668265263;
		h = (h ^ (h >> 13)) * 1274126177;

		return posMod(h ^ (h >> 16), max);
	}

	public static inline function bezier3(t:Float, p0:Float, p1:Float, p2:Float):Float {
		t = fclamp(t, 0, 1);

		var a = p0 + (p1 - p0) * t;
		var b = p1 + (p2 - p1) * t;

		return a + (b - a) * t;
	}

	public static inline function bezier4(t:Float, p0:Float, p1:Float, p2:Float, p3:Float):Float {
		t = fclamp(t, 0, 1);

		var a = p0 + (p1 - p0) * t;
		var b = p1 + (p2 - p1) * t;
		var c = p2 + (p3 - p2) * t;
		var ab = a + (b - a) * t;
		var bc = b + (c - b) * t;

		return ab + (bc - ab) * t;
	}

	public static inline function bezierFull4(t:Float, x0:Float, x1:Float, x2:Float, x3:Float, y0:Float, y1:Float, y2:Float, y3:Float):Float {
		var u = bezier4(t, x0, x1, x2, x3);

		return bezier4(u, y0, y1, y2, y3);
	}

	public static inline function rotateX(x:Float, y:Float, rotCenterX:Float, rotCenterY:Float, ang:Float):Float {
		var dx = x - rotCenterX;
		var dy = y - rotCenterY;

		return rotCenterX + dx * Math.cos(ang) + dy * Math.sin(ang);
	}

	public static inline function rotateY(x:Float, y:Float, rotCenterX:Float, rotCenterY:Float, ang:Float):Float {
		var dx = x - rotCenterX;
		var dy = y - rotCenterY;

		return rotCenterY - dx * Math.sin(ang) + dy * Math.cos(ang);
	}

	macro public static function pow(v:Expr, power:Expr):Expr {
		var pos = haxe.macro.Context.currentPos();
		var exponent:Int;

		switch (power.expr) {
			case EConst(CInt(s)):
				exponent = Std.parseInt(s) ?? 0;
			default:
				haxe.macro.Context.error("M.pow requires a constant Int exponent", power.pos);
				exponent = 0;
		}

		if (exponent < 1 || exponent > 256)
			haxe.macro.Context.error("M.pow exponent must be in 1...256", power.pos);

		var result = {expr: EParenthesis(v), pos: pos};

		for (_ in 1...exponent)
			result = {expr: EBinop(OpMult, result, v), pos: pos};

		return result;
	}
}
