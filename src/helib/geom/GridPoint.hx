package helib.geom;

/**
	Integer 2D point with equality, distance helpers, and string formatting.
**/
class GridPoint {
	public var x:Int;
	public var y:Int;

	public inline function new(x:Int, y:Int) {
		this.x = x;
		this.y = y;
	}

	public var cx(get, set):Int;

	inline function get_cx():Int
		return x;

	inline function set_cx(v:Int):Int
		return x = v;

	public var cy(get, set):Int;

	inline function get_cy():Int
		return y;

	inline function set_cy(v:Int):Int
		return y = v;

	public inline function equals(o:GridPoint):Bool
		return o != null && x == o.x && y == o.y;

	@:keep public function toString():String
		return '<$x,$y>';
}
