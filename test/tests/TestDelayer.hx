package tests;

import helib.Delayer;
import utest.Assert;

class TestDelayer extends utest.Test {
	function testAddAndUpdate() {
		var d = new Delayer(60);
		var count = 0;
		d.addF("a", function() count++, 2);
		Assert.isTrue(d.hasId("a"));

		d.update(1);
		Assert.equals(0, count);
		d.update(1);
		Assert.equals(1, count);
		Assert.isFalse(d.hasId("a"));
	}

	function testSeconds() {
		var d = new Delayer(60);
		var fired = false;
		d.addS("s", function() fired = true, 1);

		d.update(59);
		Assert.isFalse(fired);
		d.update(1);
		Assert.isTrue(fired);
	}

	function testCancel() {
		var d = new Delayer(60);
		var fired = false;
		d.addS("x", function() fired = true, 1);
		d.cancelById("x");
		d.update(60);
		Assert.isFalse(fired);
	}

	function testCompleteEverything() {
		var d = new Delayer(60);
		var n = 0;
		d.addS(null, function() n++, 1);
		d.addS(null, function() n++, 2);
		d.completeEverything();
		Assert.equals(2, n);
		Assert.isFalse(d.hasAny());
	}

	function testRunImmediately() {
		var d = new Delayer(60);
		var n = 0;
		d.addS("y", function() n++, 1);
		d.runImmediately("y");
		Assert.equals(1, n);
		Assert.isFalse(d.hasId("y"));
	}
}
