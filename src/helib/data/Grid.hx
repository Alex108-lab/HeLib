package helib.data;

/**
	Row-major 2D grid of nullable values with bounds-checked access.
**/
@:allow(helib.data.GridIterator)
class Grid<T> {
	public var wid(default, null):Int;
	public var hei(default, null):Int;

	var data:Array<Null<T>>;

	public function new(w:Int, h:Int) {
		wid = w < 0 ? 0 : w;
		hei = h < 0 ? 0 : h;
		data = [];
		data.resize(wid * hei);
	}

	public inline function isValid(x:Int, y:Int):Bool
		return x >= 0 && y >= 0 && x < wid && y < hei;

	inline function coordId(x:Int, y:Int):Int
		return y * wid + x;

	public inline function get(x:Int, y:Int):Null<T>
		return isValid(x, y) ? data[coordId(x, y)] : null;

	public inline function set(x:Int, y:Int, v:T):Void {
		if (isValid(x, y))
			data[coordId(x, y)] = v;
	}

	public inline function hasValue(x:Int, y:Int):Bool
		return isValid(x, y) && data[coordId(x, y)] != null;

	public inline function remove(x:Int, y:Int):Void {
		if (isValid(x, y))
			data[coordId(x, y)] = null;
	}

	public function fill(v:T):Void {
		for (i in 0...data.length)
			data[i] = v;
	}

	public function empty():Void {
		for (i in 0...data.length)
			data[i] = null;
	}

	public function iterator():GridIterator<T>
		return new GridIterator(this);

	public function dispose(?disposer:T->Void):Void {
		if (disposer != null)
			for (v in data)
				if (v != null)
					disposer(v);

		data = [];
	}
}

class GridIterator<T> {
	var grid:Grid<T>;
	var idx:Int = 0;

	public var x(default, null):Int = 0;
	public var y(default, null):Int = 0;

	public inline function new(grid:Grid<T>)
		this.grid = grid;

	public inline function hasNext():Bool
		return idx < grid.data.length;

	public function next():Null<T> {
		var v = grid.data[idx];

		x = idx % grid.wid;
		y = Std.int(idx / grid.wid);
		idx++;

		return v;
	}
}
