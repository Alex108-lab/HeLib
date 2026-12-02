package tests;

import helib.Rand;
import utest.Assert;

class TestRand extends utest.Test {
	function testRandRange() {
		var r = new Rand(1234);
		for (_ in 0...1000) {
			var v = r.rand();
			Assert.isTrue(v >= 0 && v < 1, "rand in [0,1): " + v);
		}
	}

	function testDeterministic() {
		var a = new Rand(42);
		var b = new Rand(42);
		for (_ in 0...50)
			Assert.floatEquals(a.rand(), b.rand(), 1e-12);
	}

	function testClone() {
		var a = new Rand(7);
		for (_ in 0...10)
			a.rand();
		var b = a.clone();
		for (_ in 0...10)
			Assert.floatEquals(a.rand(), b.rand(), 1e-12);
	}

	function testIRange() {
		var r = new Rand(99);
		for (_ in 0...1000) {
			var v = r.irange(1, 6);
			Assert.isTrue(v >= 1 && v <= 6);
		}
		for (_ in 0...1000) {
			var v = r.irange(6, 1);
			Assert.isTrue(v >= 1 && v <= 6);
		}
	}

	function testRandomBounds() {
		var r = new Rand(5);
		for (_ in 0...1000) {
			var v = r.random(10);
			Assert.isTrue(v >= 0 && v < 10);
		}
	}

	function testArrayShuffle() {
		var r = new Rand(3);
		var arr = [1, 2, 3, 4, 5];
		r.arrayShuffle(arr);
		Assert.equals(5, arr.length);
		arr.sort(function(a, b) return a - b);
		Assert.equals("1,2,3,4,5", arr.join(","));
	}
}
