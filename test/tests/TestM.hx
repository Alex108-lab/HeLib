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
}
