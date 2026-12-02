package helib;

/**
	Deterministic pseudo-random generator (xorshift32).
**/
class Rand {
	public static var GLOBAL(default, null):Rand = new Rand(Std.int(Date.now().getTime()));

	var state:Int;
	var seed:Int;

	public function new(seed:Int, init:Bool = true) {
		this.seed = seed;
		state = seed == 0 ? 0x1BADB002 : seed;

		if (init)
			initSeed(seed);
	}

	public function initSeed(n:Int, k:Int = 5):Void {
		seed = n;
		state = n == 0 ? 0x1BADB002 : n;

		for (_ in 0...k)
			nextInt();
	}

	public function addSeed(d:Int):Void {
		seed += d;
		state ^= d;
	}

	public function getSeed():Int
		return seed;

	public function clone():Rand {
		var r = new Rand(seed, false);
		r.state = state;

		return r;
	}

	inline function nextInt():Int {
		var x = state;
		x ^= x << 13;
		x ^= x >>> 17;
		x ^= x << 5;

		state = x;

		return x;
	}

	public inline function rand():Float
		return (nextInt() & 0x7FFFFFFF) / 2147483648.0;

	public inline function random(n:Int):Int {
		if (n <= 0)
			return 0;

		return Std.int(rand() * n) % n;
	}

	public inline function range(min:Float, max:Float, sign:Bool = false):Float {
		var v = min + rand() * (max - min);

		return sign && rand() < 0.5 ? -v : v;
	}

	public inline function irange(min:Int, max:Int, sign:Bool = false):Int {
		if (max < min) {
			var t = min;

			min = max;
			max = t;
		}

		var v = min + Std.int(rand() * (max - min + 1));
		if (v > max)
			v = max;

		return sign && rand() < 0.5 ? -v : v;
	}

	public inline function around(v:Float, pct:Float = 10, sign:Bool = false):Float {
		var d = v * pct / 100;
		var out = v + (rand() * 2 - 1) * d;

		return sign && rand() < 0.5 ? -out : out;
	}

	public inline function either<T>(a:T, b:T, pctChanceForA:Float = 0.5):T
		return rand() < pctChanceForA ? a : b;

	public inline function sign():Int
		return rand() < 0.5 ? -1 : 1;

	public inline function pcti(p:Int):Bool
		return random(100) < p;

	public inline function pctf(p:Float):Bool
		return rand() * 100 < p;

	public inline function arrayPick<T>(a:Array<T>):Null<T>
		return a.length == 0 ? null : a[random(a.length)];

	public function arraySplice<T>(a:Array<T>):Null<T> {
		if (a.length == 0)
			return null;

		return a.splice(random(a.length), 1)[0];
	}

	public function arrayShuffle<T>(a:Array<T>):Array<T> {
		var i = a.length;
		while (i > 1) {
			i--;

			var j = random(i + 1);
			var t = a[i];

			a[i] = a[j];
			a[j] = t;
		}

		return a;
	}
}
