package helib.geom;

import helib.M;

/**
	Engine-agnostic geometry helpers: overlaps, containment, line intersections,
	and centered rectangle iteration.
**/
class Geom {
	public static inline function rectOverlapsRect(aX:Float, aY:Float, aWid:Float, aHei:Float, bX:Float, bY:Float, bWid:Float, bHei:Float):Bool
		return aX < bX + bWid && aX + aWid > bX && aY < bY + bHei && aY + aHei > bY;

	public static inline function rectTouchesRect(aX:Float, aY:Float, aWid:Float, aHei:Float, bX:Float, bY:Float, bWid:Float, bHei:Float):Bool
		return aX <= bX + bWid && aX + aWid >= bX && aY <= bY + bHei && aY + aHei >= bY;

	public static inline function circleOverlapsCircle(xA:Float, yA:Float, rA:Float, xB:Float, yB:Float, rB:Float):Bool {
		var dx = xB - xA;
		var dy = yB - yA;
		var r = rA + rB;

		return dx * dx + dy * dy < r * r;
	}

	public static inline function circleTouchesCircle(xA:Float, yA:Float, rA:Float, xB:Float, yB:Float, rB:Float):Bool {
		var dx = xB - xA;
		var dy = yB - yA;
		var r = rA + rB;

		return dx * dx + dy * dy <= r * r;
	}

	public static inline function rectOverlapsCircle(rx:Float, ry:Float, rWid:Float, rHei:Float, circleX:Float, circleY:Float, radius:Float):Bool {
		var nx = M.fclamp(circleX, rx, rx + rWid);
		var ny = M.fclamp(circleY, ry, ry + rHei);
		var dx = circleX - nx;
		var dy = circleY - ny;

		return dx * dx + dy * dy < radius * radius;
	}

	public static inline function rectTouchesCircle(rx:Float, ry:Float, rWid:Float, rHei:Float, circleX:Float, circleY:Float, radius:Float):Bool {
		var nx = M.fclamp(circleX, rx, rx + rWid);
		var ny = M.fclamp(circleY, ry, ry + rHei);
		var dx = circleX - nx;
		var dy = circleY - ny;

		return dx * dx + dy * dy <= radius * radius;
	}

	public static inline function pointInsideRect(ptX:Float, ptY:Float, rx:Float, ry:Float, rWid:Float, rHei:Float):Bool
		return ptX >= rx && ptX <= rx + rWid && ptY >= ry && ptY <= ry + rHei;

	public static inline function pointInsideCircle(ptX:Float, ptY:Float, circleX:Float, circleY:Float, radius:Float):Bool {
		var dx = ptX - circleX;
		var dy = ptY - circleY;

		return dx * dx + dy * dy <= radius * radius;
	}

	inline static function ccw(ax:Float, ay:Float, bx:Float, by:Float, cx:Float, cy:Float):Float
		return (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);

	public static function lineIntersectsLine(ax1:Float, ay1:Float, ax2:Float, ay2:Float, bx1:Float, by1:Float, bx2:Float, by2:Float):Bool {
		var d1 = ccw(ax1, ay1, ax2, ay2, bx1, by1);
		var d2 = ccw(ax1, ay1, ax2, ay2, bx2, by2);
		var d3 = ccw(bx1, by1, bx2, by2, ax1, ay1);
		var d4 = ccw(bx1, by1, bx2, by2, ax2, ay2);

		return ((d1 > 0 && d2 < 0) || (d1 < 0 && d2 > 0)) && ((d3 > 0 && d4 < 0) || (d3 < 0 && d4 > 0));
	}

	public static function lineIntersectsRect(x1:Float, y1:Float, x2:Float, y2:Float, rx:Float, ry:Float, w:Float, h:Float):Bool {
		if (pointInsideRect(x1, y1, rx, ry, w, h) || pointInsideRect(x2, y2, rx, ry, w, h))
			return true;

		if (lineIntersectsLine(x1, y1, x2, y2, rx, ry, rx + w, ry))
			return true;

		if (lineIntersectsLine(x1, y1, x2, y2, rx + w, ry, rx + w, ry + h))
			return true;

		if (lineIntersectsLine(x1, y1, x2, y2, rx + w, ry + h, rx, ry + h))
			return true;

		return lineIntersectsLine(x1, y1, x2, y2, rx, ry + h, rx, ry);
	}

	public static function iterateCenteredRect(centerX:Int, centerY:Int, radiusX:Int, radiusY:Int, cb:Int->Int->Void):Void {
		var x0 = centerX - radiusX;
		var x1 = centerX + radiusX;
		var y0 = centerY - radiusY;
		var y1 = centerY + radiusY;

		for (y in y0...y1 + 1)
			for (x in x0...x1 + 1)
				cb(x, y);
	}

	public static inline function iterateCenteredSquare(centerX:Int, centerY:Int, radius:Int, cb:Int->Int->Void):Void
		iterateCenteredRect(centerX, centerY, radius, radius, cb);
}
