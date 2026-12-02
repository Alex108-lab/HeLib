package helib.data;

/**
	A capacity-bounded array with optional auto-expansion.

	When `preserveOrder` is `false`, removals fill the gap with the last element,
	which keeps operations O(1) at the cost of reordering.
**/
@:allow(helib.data.FixedArrayIterator)
class FixedArray<T> {
	public var name:Null<String>;
	public var preserveOrder:Bool = false;

	var values:Array<T>;
	var nalloc:Int = 0;
	var autoExpandSize:Int = 0;

	public function new(?name:String, maxSize:Int) {
		this.name = name;

		values = [];
		values.resize(maxSize < 0 ? 0 : maxSize);
	}

	public var allocated(get, never):Int;

	inline function get_allocated():Int
		return nalloc;

	public var maxSize(get, never):Int;

	inline function get_maxSize():Int
		return values.length;

	public function iterator():FixedArrayIterator<T>
		return new FixedArrayIterator(this);

	public inline function exists(idx:Int):Bool
		return idx >= 0 && idx < nalloc;

	public inline function get(idx:Int):Null<T>
		return exists(idx) ? values[idx] : null;

	public function set(idx:Int, v:T):T {
		if (idx < 0)
			return v;

		if (idx >= values.length) {
			if (autoExpandSize <= 0)
				return v;

			while (idx >= values.length)
				values.resize(values.length + autoExpandSize);
		}

		values[idx] = v;

		if (idx >= nalloc)
			nalloc = idx + 1;

		return v;
	}

	public function enableAutoExpand(sizeIncrease:Int):Void {
		if (sizeIncrease > 0)
			autoExpandSize = sizeIncrease;
	}

	public function push(e:T):Bool {
		if (nalloc >= values.length) {
			if (autoExpandSize <= 0)
				return false;

			values.resize(values.length + autoExpandSize);
		}

		values[nalloc++] = e;

		return true;
	}

	public function pop():Null<T> {
		if (nalloc == 0)
			return null;

		nalloc--;

		return values[nalloc];
	}

	public function shift():Null<T> {
		if (nalloc == 0)
			return null;

		var v = values[0];

		if (preserveOrder) {
			for (i in 1...nalloc)
				values[i - 1] = values[i];
		} else {
			values[0] = values[nalloc - 1];
		}

		nalloc--;

		return v;
	}

	public function remove(e:T):Bool {
		for (i in 0...nalloc)
			if (values[i] == e) {
				removeIndex(i);

				return true;
			}

		return false;
	}

	public function removeIndex(idx:Int):Void {
		if (!exists(idx))
			return;

		if (preserveOrder) {
			for (i in idx + 1...nalloc)
				values[i - 1] = values[i];
		} else {
			values[idx] = values[nalloc - 1];
		}

		nalloc--;
	}

	public function empty():Void
		nalloc = 0;

	public function contains(e:T):Bool {
		for (i in 0...nalloc)
			if (values[i] == e)
				return true;

		return false;
	}

	public function first():Null<T>
		return nalloc > 0 ? values[0] : null;

	public function last():Null<T>
		return nalloc > 0 ? values[nalloc - 1] : null;

	public function oneRandomly():Null<T>
		return nalloc == 0 ? null : values[Std.random(nalloc)];

	public function pickRandom(?rnd:Int->Int, removeAfterPick:Bool = false):Null<T> {
		if (nalloc == 0)
			return null;

		var f = rnd == null ? Std.random : rnd;
		var idx = f(nalloc);
		if (idx < 0)
			idx = 0;

		if (idx >= nalloc)
			idx = nalloc - 1;

		var v = values[idx];

		if (removeAfterPick)
			removeIndex(idx);

		return v;
	}

	public function filter(fn:T->Bool):Array<T> {
		var out = [];

		for (i in 0...nalloc)
			if (fn(values[i]))
				out.push(values[i]);

		return out;
	}

	public function findFirst(fn:T->Bool):Null<T> {
		for (i in 0...nalloc)
			if (fn(values[i]))
				return values[i];
		return null;
	}

	public function toArray():Array<T> {
		var out = [];

		for (i in 0...nalloc)
			out.push(values[i]);

		return out;
	}

	public static function fromArray<T>(arr:Array<T>):FixedArray<T> {
		var fa = new FixedArray<T>(null, arr.length);

		for (v in arr)
			fa.push(v);

		return fa;
	}

	public function mapToArray<X>(fn:T->X):Array<X> {
		var out = [];

		for (i in 0...nalloc)
			out.push(fn(values[i]));

		return out;
	}

	public function shuffle(?rnd:Int->Int):Void {
		var f = rnd == null ? Std.random : rnd;
		var i = nalloc;

		while (i > 1) {
			i--;

			var j = f(i + 1);
			if (j < 0)
				j = 0;

			if (j > i)
				j = i;

			var t = values[i];

			values[i] = values[j];
			values[j] = t;
		}
	}

	public function bubbleSort(weight:T->Float):Void {
		var i = nalloc;

		while (i > 1) {
			var swapped = false;

			for (j in 0...i - 1) {
				if (weight(values[j]) > weight(values[j + 1])) {
					var t = values[j];

					values[j] = values[j + 1];
					values[j + 1] = t;
					swapped = true;
				}
			}

			if (!swapped)
				break;

			i--;
		}
	}

	public function dispose():Void {
		values = [];
		nalloc = 0;
	}
}

class FixedArrayIterator<T> {
	var arr:FixedArray<T>;
	var idx:Int = 0;

	public inline function new(arr:FixedArray<T>)
		this.arr = arr;

	public inline function hasNext():Bool
		return idx < arr.nalloc;

	public inline function next():T
		return arr.values[idx++];
}
