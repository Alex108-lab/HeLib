package tests;

import helib.M;
import utest.Assert;

class TestM extends utest.Test {
	function testWrap() {
		Assert.equals(1, M.wrap(7, 0, 5));
		Assert.equals(5, M.wrap(-1, 0, 5));
		Assert.equals(2, M.wrap(-10, 0, 5));
		Assert.equals(0, M.wrap(12, 0, 5));
		Assert.equals(2, M.wrap(-10, 5, 0));
		Assert.equals(3, M.wrap(3, 3, 3));
	}

	function testFwrap() {
		Assert.floatEquals(0.5, M.fwrap(1.5, 0, 1), 1e-9);
		Assert.floatEquals(0.5, M.fwrap(-0.5, 0, 1), 1e-9);
		Assert.floatEquals(0.75, M.fwrap(-1.25, 0, 1), 1e-9);
		Assert.floatEquals(0.25, M.fwrap(2.25, 0, 1), 1e-9);
		Assert.floatEquals(0.5, M.fwrap(2.5, 0, 1), 1e-9);
	}

	function testNearestPow2() {
		Assert.equals(1, M.nearestPow2(0));
		Assert.equals(1, M.nearestPow2(1));
		Assert.equals(2, M.nearestPow2(2));
		Assert.equals(4, M.nearestPow2(3));
		Assert.equals(4, M.nearestPow2(5));
		Assert.equals(8, M.nearestPow2(6));
	}

	function testNotZeroAndEqSgn() {
		Assert.floatEquals(0.000001, M.notZero(0), 1e-12);
		Assert.floatEquals(3, M.notZero(3), 1e-12);

		Assert.isTrue(M.eqSgn(2, 3));
		Assert.isTrue(M.eqSgn(-2, -3));
		Assert.isFalse(M.eqSgn(-2, 3));
		Assert.isTrue(M.eqSgn(0, 3));
		Assert.isFalse(M.eqSgn(0, -1));
	}

	function testGcdAndExp() {
		Assert.equals(6, M.gcd(54, 24));
		Assert.equals(6, M.gcd(-54, 24));
		Assert.equals(0, M.gcd(0, 0));

		Assert.equals(1, M.exp(2, 0));
		Assert.equals(8, M.exp(2, 3));
		Assert.equals(1, M.exp(-1, 2));
		Assert.equals(-8, M.exp(-2, 3));
	}

	function testValues() {
		Assert.isTrue(M.isValidNumber(1.5));
		Assert.isFalse(M.isValidNumber(null));
		Assert.isFalse(M.isValidNumber(Math.NaN));
		Assert.isFalse(M.isValidNumber(Math.POSITIVE_INFINITY));

		Assert.equals(7, M.nullDefault(null, 7));
		Assert.equals(3, M.nullDefault(3, 7));

		Assert.equals(1, M.ofBool(true));
		Assert.equals(0, M.ofBool(false));
	}

	function testPosModSnapAndSubRatio() {
		Assert.equals(1, M.posMod(7, 3));
		Assert.equals(2, M.posMod(-1, 3));
		Assert.equals(0, M.posMod(5, 0));

		Assert.floatEquals(0.5, M.snapValue(0.6, 0.5), 1e-9);
		Assert.floatEquals(-0.5, M.snapValue(-0.6, 0.5), 1e-9);
		Assert.floatEquals(0.6, M.snapValue(0.6, 0), 1e-9);

		Assert.floatEquals(0.25, M.subRatio(25, 0, 100), 1e-9);
		Assert.floatEquals(1, M.subRatio(200, 0, 100), 1e-9);
		Assert.floatEquals(0, M.subRatio(5, 5, 5), 1e-9);
	}

	function testPretty() {
		Assert.floatEquals(1.23, M.pretty(1.2345, 2), 1e-9);
		Assert.floatEquals(2, M.pretty(1.6, 0), 1e-9);
		Assert.floatEquals(-1.6, M.pretty(-1.64, 1), 1e-9);
	}

	function testPowMacro() {
		var x = 3.0;

		Assert.floatEquals(3, M.pow(x, 1), 1e-9);
		Assert.floatEquals(9, M.pow(x, 2), 1e-9);
		Assert.floatEquals(27, M.pow(x, 3), 1e-9);
	}

	function testBezier() {
		Assert.floatEquals(0, M.bezier3(0, 0, 1, 0.5), 1e-9);
		Assert.floatEquals(0.625, M.bezier3(0.5, 0, 1, 0.5), 1e-9);
		Assert.floatEquals(0.5, M.bezier3(1, 0, 1, 0.5), 1e-9);
		Assert.floatEquals(0, M.bezier3(-1, 0, 1, 0.5), 1e-9);
		Assert.floatEquals(0.5, M.bezier3(2, 0, 1, 0.5), 1e-9);

		Assert.floatEquals(0, M.bezier4(0, 0, 0.4, 0.9, 1), 1e-9);
		Assert.floatEquals(0.6125, M.bezier4(0.5, 0, 0.4, 0.9, 1), 1e-9);
		Assert.floatEquals(1, M.bezier4(1, 0, 0.4, 0.9, 1), 1e-9);

		Assert.floatEquals(2, M.bezierFull4(0, 0, 1, 2, 3, 2, 3, 4, 5), 1e-9);
		Assert.floatEquals(5, M.bezierFull4(1, 0, 1, 2, 3, 2, 3, 4, 5), 1e-9);
	}

	function testRotate() {
		Assert.floatEquals(3, M.rotateX(3, 4, 3, 4, M.PI), 1e-9);
		Assert.floatEquals(4, M.rotateY(3, 4, 3, 4, M.PI), 1e-9);

		Assert.floatEquals(1, M.rotateX(1, 0, 0, 0, 0), 1e-9);
		Assert.floatEquals(0, M.rotateY(1, 0, 0, 0, 0), 1e-9);

		Assert.floatEquals(0, M.rotateX(1, 0, 0, 0, M.PIHALF), 1e-9);
		Assert.floatEquals(-1, M.rotateY(1, 0, 0, 0, M.PIHALF), 1e-9);

		Assert.floatEquals(-1, M.rotateX(1, 0, 0, 0, M.PI), 1e-9);
		Assert.floatEquals(0, M.rotateY(1, 0, 0, 0, M.PI), 1e-9);
	}

	function testDistances() {
		Assert.floatEquals(25, M.distSqr(0, 0, 3, 4), 1e-9);
		Assert.equals(25, M.idistSqr(0, 0, 3, 4));
		Assert.floatEquals(5, M.dist(0, 0, 3, 4), 1e-9);

		Assert.floatEquals(2, M.distSegment(0, 2, 0, 0, 4, 0), 1e-9);
		Assert.floatEquals(4, M.distSegmentSqr(0, 2, 0, 0, 4, 0), 1e-9);
		Assert.floatEquals(1, M.distSegment(5, 0, 0, 0, 4, 0), 1e-9);
		Assert.floatEquals(Math.sqrt(2), M.distSegment(1, 1, 0, 0, 0, 0), 1e-9);
	}

	function testAngles() {
		Assert.floatEquals(M.PIHALF, M.angTo(0, 0, 0, 1), 1e-9);

		Assert.floatEquals(170, M.normalizeDeg(-190), 1e-9);
		Assert.floatEquals(180, M.normalizeDeg(540), 1e-9);
		Assert.floatEquals(-180, M.normalizeDeg(-540), 1e-9);
		Assert.floatEquals(-20, M.degSubstract(350, 10), 1e-9);
		Assert.floatEquals(20, M.degDistance(350, 10), 1e-9);

		Assert.floatEquals(M.PIHALF, M.normalizeRad(M.PI * 2.5), 1e-9);
		Assert.floatEquals(-M.PIHALF, M.normalizeRad(-M.PI * 2.5), 1e-9);
		Assert.floatEquals(-0.2 * M.PI, M.radSubstract(M.PI * 0.9, -M.PI * 0.9), 1e-9);
		Assert.floatEquals(0.2 * M.PI, M.radDistance(M.PI * 0.9, -M.PI * 0.9), 1e-9);

		Assert.floatEquals(0.5, M.radClamp(0.8, 0, 0.5), 1e-9);
		Assert.floatEquals(-0.5, M.radClamp(-0.8, 0, 0.5), 1e-9);
		Assert.floatEquals(0.2, M.radClamp(0.2, 0, 0.5), 1e-9);
		Assert.isTrue(M.radCloseTo(0.1, 0, 0.2));
		Assert.isFalse(M.radCloseTo(0.3, 0, 0.2));

		Assert.floatEquals(0, M.wrapTo(0, 10), 1e-9);
		Assert.floatEquals(-10, M.wrapTo(10, 10), 1e-9);
		Assert.floatEquals(-5, M.wrapTo(15, 10), 1e-9);
		Assert.floatEquals(5, M.wrapTo(-15, 10), 1e-9);
		Assert.floatEquals(0, M.wrapTo(20, 10), 1e-9);
		Assert.floatEquals(-M.PIHALF, M.wrapToPi(M.PI * 1.5), 1e-9);
		Assert.floatEquals(M.PIHALF, M.wrapToPi(-M.PI * 1.5), 1e-9);
	}

	function testRandomHelpers() {
		var half = function() return 0.5;

		Assert.floatEquals(0.5, M.frand(half), 1e-9);
		Assert.floatEquals(5, M.frandRange(0, 10, half), 1e-9);
		Assert.floatEquals(0, M.frandRangeSym(10, half), 1e-9);

		Assert.equals(5, M.rand(10, half));
		Assert.equals(0, M.rand(0, half));
		Assert.equals(0, M.rand(-5, half));
		Assert.equals(5, M.randRange(1, 9, half));
		Assert.equals(0, M.randRange(-5, 5, half));
		Assert.equals(0, M.randRangeSym(5, half));

		var v1 = M.randSeedCoords(1, 2, 3, 100);
		var v2 = M.randSeedCoords(1, 2, 3, 100);

		Assert.equals(v1, v2);
		Assert.isTrue(v1 >= 0 && v1 < 100);
		Assert.equals(0, M.randSeedCoords(1, 2, 3, 0));
	}
}
