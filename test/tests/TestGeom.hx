package tests;

import helib.geom.Bresenham;
import helib.geom.Geom;
import utest.Assert;

class TestGeom extends utest.Test {
	function testRectOverlaps() {
		Assert.isTrue(Geom.rectOverlapsRect(0, 0, 10, 10, 5, 5, 10, 10));
		Assert.isFalse(Geom.rectOverlapsRect(0, 0, 10, 10, 20, 20, 5, 5));
	}

	function testCircleOverlaps() {
		Assert.isTrue(Geom.circleOverlapsCircle(0, 0, 5, 6, 0, 5));
		Assert.isFalse(Geom.circleOverlapsCircle(0, 0, 5, 20, 0, 5));
	}

	function testPointInside() {
		Assert.isTrue(Geom.pointInsideRect(5, 5, 0, 0, 10, 10));
		Assert.isFalse(Geom.pointInsideRect(15, 5, 0, 0, 10, 10));
		Assert.isTrue(Geom.pointInsideCircle(0, 0, 0, 0, 5));
	}

	function testThinLineCanonicalOrder() {
		var a = Bresenham.getThinLine(0, 0, 3, 0);
		var b = Bresenham.getThinLine(3, 0, 0, 0);

		Assert.equals(4, a.length);
		for (i in 0...a.length) {
			Assert.equals(a[i].x, b[i].x);
			Assert.equals(a[i].y, b[i].y);
		}
	}

	function testThinLineRespectOrder() {
		var forward = Bresenham.getThinLine(0, 0, 3, 0, true);
		var reverse = Bresenham.getThinLine(3, 0, 0, 0, true);

		Assert.equals(0, forward[0].x);
		Assert.equals(3, forward[forward.length - 1].x);
		Assert.equals(3, reverse[0].x);
		Assert.equals(0, reverse[reverse.length - 1].x);
	}

	function testCirclePoints() {
		Assert.isTrue(Bresenham.getCircle(0, 0, 3).length > 0);
	}
}
