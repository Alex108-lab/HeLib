package tests;

import helib.Cooldown;
import utest.Assert;

class TestCooldown extends utest.Test {
	function testBasics() {
		var c = new Cooldown(60);
		c.setF("x", 60);

		Assert.isTrue(c.has("x"));
		Assert.floatEquals(60, c.getF("x"), 1e-9);
		Assert.floatEquals(1, c.getS("x"), 1e-9);
		Assert.floatEquals(1, c.getRatio("x"), 1e-9);

		c.update(30);
		Assert.floatEquals(0.5, c.getRatio("x"), 1e-9);
	}

	function testCompletion() {
		var c = new Cooldown(60);
		var done = false;
		c.setS("x", 1, true, function() done = true);
		c.update(60);

		Assert.isTrue(done);
		Assert.isFalse(c.has("x"));
	}

	function testCountLimit() {
		var old = Cooldown.DEFAULT_COUNT_LIMIT;
		Cooldown.DEFAULT_COUNT_LIMIT = 2;
		var c = new Cooldown(60);
		c.setF("a", 10);
		c.setF("b", 10);
		c.setF("c", 10);

		Assert.equals(2, c.count());
		Assert.isTrue(c.has("a"));
		Assert.isTrue(c.has("b"));
		Assert.isFalse(c.has("c"));
		Cooldown.DEFAULT_COUNT_LIMIT = old;
	}

	function testUnlimited() {
		var old = Cooldown.DEFAULT_COUNT_LIMIT;
		Cooldown.DEFAULT_COUNT_LIMIT = 0;
		var c = new Cooldown(60);
		for (i in 0...100)
			c.setF("k" + i, 10);

		Assert.equals(100, c.count());
		Cooldown.DEFAULT_COUNT_LIMIT = old;
	}
}
