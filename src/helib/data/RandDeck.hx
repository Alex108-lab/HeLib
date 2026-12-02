package helib.data;

/**
	Shuffle-bag deck: draws every element once before reshuffling.
**/
class RandDeck<T> {
	public var size(default, null):Int = 0;
	public var autoShuffle:Bool = true;

	var pool:Array<T> = [];
	var curIdx:Int = 0;
	var rnd:Int->Int;

	public function new(?rnd:Int->Int, ?values:Array<T>) {
		this.rnd = rnd == null ? Std.random : rnd;

		if (values != null)
			for (v in values)
				push(v);
	}

	public inline function push(v:T, n:Int = 1):Void {
		for (_ in 0...n)
			pool.push(v);
		size = pool.length;
	}

	public function shuffle():Void {
		var i = pool.length;
		while (i > 1) {
			i--;

			var j = rnd(i + 1);
			if (j < 0)
				j = 0;

			if (j > i)
				j = i;

			var t = pool[i];

			pool[i] = pool[j];
			pool[j] = t;
		}

		curIdx = 0;
	}

	public inline function countRemaining():Int
		return size - curIdx;

	public function clear():Void {
		pool = [];
		curIdx = 0;
		size = 0;
	}

	public function draw():Null<T> {
		if (size == 0)
			return null;

		if (curIdx >= size) {
			if (!autoShuffle)
				return null;

			shuffle();
		}

		return pool[curIdx++];
	}

	public inline function peekNextDraw():Null<T> {
		if (size == 0)
			return null;

		return pool[curIdx >= size ? 0 : curIdx];
	}

	public function getRemainingElements():Array<T>
		return pool.slice(curIdx);

	public function getAllElements():Array<T>
		return pool.copy();
}
