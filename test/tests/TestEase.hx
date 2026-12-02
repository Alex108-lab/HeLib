package tests;

import helib.Ease;
import utest.Assert;

class TestEase extends utest.Test {
	function testEndpoints() {
		var curves = [
			Ease.linear, Ease.inQuad, Ease.outQuad, Ease.inOutQuad,
			Ease.inCubic, Ease.outCubic, Ease.inOutCubic,
			Ease.inBack, Ease.outBack, Ease.inOutBack,
			Ease.inElastic, Ease.outElastic, Ease.inOutElastic,
			Ease.outBounce, Ease.inBounce, Ease.inOutBounce
		];

		for (f in curves) {
			Assert.floatEquals(0, f(0), 1e-9);
			Assert.floatEquals(1, f(1), 1e-9);
		}
	}

	function testLookup() {
		Assert.floatEquals(Ease.linear(0.3), Ease.get(null)(0.3), 1e-9);
		Assert.floatEquals(Ease.linear(0.3), Ease.get("missing")(0.3), 1e-9);
		Assert.floatEquals(0.5, Ease.get("linear")(0.5), 1e-9);

		Ease.set("custom", function(t) return t * t);
		Assert.floatEquals(0.25, Ease.get("custom")(0.5), 1e-9);
	}
}
