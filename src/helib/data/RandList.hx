package helib.data;

/**
	Weighted random list.
**/
class RandList<T> {
	public var totalProba(default, null):Int = 0;

	var values:Array<T> = [];
	var weights:Array<Int> = [];
	var rnd:Int->Int;

	public function new(?rnd:Int->Int, ?arr:Array<T>) {
		this.rnd = rnd == null ? Std.random : rnd;

		if (arr != null)
			for (v in arr)
				add(v);
	}

	public var length(get, never):Int;

	inline function get_length():Int
		return values.length;

	public function clear():Void {
		values = [];
		weights = [];
		totalProba = 0;
	}

	public function add(e:T, proba:Int = 1):Void {
		if (proba <= 0)
			return;

		values.push(e);
		weights.push(proba);
		totalProba += proba;
	}

	public function addArray(arr:Array<T>, proba:Int = 1):Void
		for (v in arr)
			add(v, proba);

	public function setProba(v:T, p:Int):Void {
		var np = p < 0 ? 0 : p;

		for (i in 0...values.length) {
			if (values[i] == v) {
				totalProba += np - weights[i];
				weights[i] = np;

				return;
			}
		}
	}

	public function contains(v:T):Bool {
		for (x in values)
			if (x == v)
				return true;

		return false;
	}

	public function remove(v:T):Bool {
		for (i in 0...values.length) {
			if (values[i] == v) {
				totalProba -= weights[i];
				values.splice(i, 1);
				weights.splice(i, 1);

				return true;
			}
		}

		return false;
	}

	public function filter(keep:T->Bool):RandList<T> {
		var out = new RandList<T>(rnd);

		for (i in 0...values.length)
			if (keep(values[i]))
				out.add(values[i], weights[i]);

		return out;
	}

	function drawIndex(f:Int->Int):Int {
		if (totalProba <= 0)
			return -1;

		var r = f(totalProba);
		if (r < 0)
			r = 0;

		var acc = 0;

		for (i in 0...values.length) {
			acc += weights[i];

			if (r < acc)
				return i;
		}

		return values.length - 1;
	}

	public function draw(?rndFunc:Int->Int):Null<T> {
		var i = drawIndex(rndFunc == null ? rnd : rndFunc);

		return i < 0 ? null : values[i];
	}

	public function drawAndRemove(?rndFunc:Int->Int):Null<T> {
		var i = drawIndex(rndFunc == null ? rnd : rndFunc);
		if (i < 0)
			return null;

		var v = values[i];

		totalProba -= weights[i];
		values.splice(i, 1);
		weights.splice(i, 1);

		return v;
	}

	public function filteredDraw(keep:T->Bool, ?rndFunc:Int->Int):Null<T>
		return filter(keep).draw(rndFunc);

	public inline function getValues():Array<T>
		return values.copy();

	public function getProba(v:T):Int {
		for (i in 0...values.length)
			if (values[i] == v)
				return weights[i];

		return 0;
	}

	public function getProbaPct(v:T):Float
		return totalProba <= 0 ? 0 : getProba(v) * 100 / totalProba;

	public inline function isEmpty():Bool
		return values.length == 0;
}
