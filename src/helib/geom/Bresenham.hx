package helib.geom;

/**
	Integer line, circle, and disc iteration, including raycasts.
**/
class Bresenham {
	/**
		Returns the points of a thin line.
		When `respectOrder` is `true` the points follow the traversal from `(x0, y0)` to `(x1, y1)`.
		Otherwise the result is sorted by `y` then `x`, so reversing the endpoints yields the same array.
	**/
	public static function getThinLine(x0:Int, y0:Int, x1:Int, y1:Int, respectOrder:Bool = false):Array<GridPoint> {
		var points:Array<GridPoint> = [];

		iterateThinLine(x0, y0, x1, y1, function(x, y) points.push(new GridPoint(x, y)));

		if (!respectOrder)
			points.sort(sortByYX);

		return points;
	}

	/**
		Returns the points of a thick line.
		When `respectOrder` is `true` the points follow the traversal from `(x0, y0)` to `(x1, y1)`.
		Otherwise the result is sorted by `y` then `x`, so reversing the endpoints yields the same array.
	**/
	public static function getThickLine(x0:Int, y0:Int, x1:Int, y1:Int, respectOrder:Bool = false):Array<GridPoint> {
		var points:Array<GridPoint> = [];

		iterateThickLine(x0, y0, x1, y1, function(x, y) points.push(new GridPoint(x, y)));

		if (!respectOrder)
			points.sort(sortByYX);

		return points;
	}

	static function sortByYX(a:GridPoint, b:GridPoint):Int {
		if (a.y != b.y)
			return a.y - b.y;

		return a.x - b.x;
	}

	public static function iterateThinLine(x0:Int, y0:Int, x1:Int, y1:Int, cb:Int->Int->Void):Void {
		var dx = Std.int(Math.abs(x1 - x0));
		var sx = x0 < x1 ? 1 : -1;
		var dy = -Std.int(Math.abs(y1 - y0));
		var sy = y0 < y1 ? 1 : -1;
		var err = dx + dy;

		while (true) {
			cb(x0, y0);

			if (x0 == x1 && y0 == y1)
				break;

			var e2 = 2 * err;
			if (e2 >= dy) {
				err += dy;
				x0 += sx;
			}

			if (e2 <= dx) {
				err += dx;
				y0 += sy;
			}
		}
	}

	public static function iterateThickLine(x0:Int, y0:Int, x1:Int, y1:Int, cb:Int->Int->Void):Void {
		var dx = x1 - x0;
		var dy = y1 - y0;
		var nx = Std.int(Math.abs(dx));
		var ny = Std.int(Math.abs(dy));
		var sx = dx > 0 ? 1 : (dx < 0 ? -1 : 0);
		var sy = dy > 0 ? 1 : (dy < 0 ? -1 : 0);
		var x = x0;
		var y = y0;
		var ix = 0;
		var iy = 0;

		cb(x, y);

		while (ix < nx || iy < ny) {
			var decision = (1 + 2 * ix) * ny - (1 + 2 * iy) * nx;
			if (decision == 0) {
				x += sx;
				y += sy;
				ix++;
				iy++;

				cb(x, y);
			} else if (decision < 0) {
				x += sx;
				ix++;

				cb(x, y);

				if (sy != 0)
					cb(x, y - sy);
			} else {
				y += sy;
				iy++;

				cb(x, y);

				if (sx != 0)
					cb(x - sx, y);
			}
		}
	}

	public static function getCircle(x0:Int, y0:Int, radius:Int):Array<GridPoint> {
		var points:Array<GridPoint> = [];

		iterateCircle(x0, y0, radius, function(x, y) points.push(new GridPoint(x, y)));

		return points;
	}

	public static function getDisc(x0:Int, y0:Int, radius:Int):Array<GridPoint> {
		var points:Array<GridPoint> = [];

		iterateDisc(x0, y0, radius, function(x, y) points.push(new GridPoint(x, y)));

		return points;
	}

	public static function iterateCircle(cx:Int, cy:Int, radius:Int, cb:Int->Int->Void):Void {
		var seen = new Map<Int, Bool>();

		function add(px:Int, py:Int) {
			var key = px * 73856093 ^ py * 19349663;

			if (!seen.exists(key)) {
				seen.set(key, true);

				cb(px, py);
			}
		}

		var x = radius;
		var y = 0;
		var err = 0;

		while (x >= y) {
			add(cx + x, cy + y);
			add(cx + y, cy + x);
			add(cx - y, cy + x);
			add(cx - x, cy + y);
			add(cx - x, cy - y);
			add(cx - y, cy - x);
			add(cx + y, cy - x);
			add(cx + x, cy - y);

			y++;

			if (err <= 0)
				err += 2 * y + 1;

			if (err > 0) {
				x--;
				err -= 2 * x + 1;
			}
		}
	}

	public static function iterateDisc(cx:Int, cy:Int, radius:Int, cb:Int->Int->Void):Void {
		var r2 = radius * radius;

		for (dy in -radius...radius + 1) {
			var span = Std.int(Math.sqrt(r2 - dy * dy));

			for (dx in -span...span + 1)
				cb(cx + dx, cy + dy);
		}
	}

	public static inline function checkRect(fx:Int, fy:Int, w:Int, h:Int, checkCb:Int->Int->Bool):Bool {
		for (y in fy...fy + h)
			for (x in fx...fx + w)
				if (!checkCb(x, y))
					return false;

		return true;
	}

	public static inline function iterateThinLineChecked(x0:Int, y0:Int, x1:Int, y1:Int, cb:Int->Int->Bool):Bool {
		var ok = true;

		iterateThinLine(x0, y0, x1, y1, function(x, y) {
			if (ok && !cb(x, y))
				ok = false;
		});

		return ok;
	}

	public static function checkThinLine(x0:Int, y0:Int, x1:Int, y1:Int, rayCanPass:Int->Int->Bool):Bool
		return iterateThinLineChecked(x0, y0, x1, y1, rayCanPass);

	public static function checkThickLine(x0:Int, y0:Int, x1:Int, y1:Int, rayCanPass:Int->Int->Bool):Bool {
		var ok = true;

		iterateThickLine(x0, y0, x1, y1, function(x, y) {
			if (ok && !rayCanPass(x, y))
				ok = false;
		});

		return ok;
	}

	public static function checkDisc(x0:Int, y0:Int, radius:Int, checkCb:Int->Int->Bool):Bool {
		var ok = true;

		iterateDisc(x0, y0, radius, function(x, y) {
			if (ok && !checkCb(x, y))
				ok = false;
		});

		return ok;
	}
}
