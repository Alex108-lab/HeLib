package tests;

import helib.heaps.TinyTween;
import utest.Assert;

class TestTinyTween extends utest.Test {
	function testTween() {
		var t = new TinyTween(60);
		var completed = false;
		t.then(function() completed = true);

		t.start(0, 1, 1, Linear);
		Assert.floatEquals(0, t.curValue, 1e-9);
		Assert.isTrue(t.isCurrentlyRunning());
		Assert.isFalse(t.isComplete());

		Assert.isTrue(t.update(30));
		Assert.floatEquals(0.5, t.curValue, 1e-9);
		Assert.isFalse(completed);

		Assert.isFalse(t.update(30));
		Assert.floatEquals(1, t.curValue, 1e-9);
		Assert.isTrue(completed);
		Assert.isFalse(t.isCurrentlyRunning());
		Assert.isTrue(t.isComplete());
	}
}
