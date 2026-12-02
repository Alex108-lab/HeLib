package tests;

import helib.Col;
import utest.Assert;

class TestCol extends utest.Test {
	function testFromRGBi() {
		var c = Col.fromRGBi(0x12, 0x34, 0x56);
		Assert.equals(0x12, c.ri);
		Assert.equals(0x34, c.gi);
		Assert.equals(0x56, c.bi);
		Assert.equals(0, c.ai);
		Assert.equals(0x123456, c.toInt());
	}

	function testParseHex() {
		Assert.equals(0xFF0000, Col.parseHex("#f00").toInt());
		Assert.equals(0xFF0000, Col.parseHex("f00").toInt());
		Assert.equals(0x888888, Col.parseHex("#888888").toInt());

		var c = Col.parseHex("#8f00");
		Assert.equals(255, c.ri);
		Assert.equals(0, c.gi);
		Assert.equals(0, c.bi);
		Assert.equals(136, c.ai);
	}

	function testMix() {
		var c = Col.mix(Col.black(), Col.white(), 0.5);
		Assert.equals(128, c.ri);
		Assert.equals(128, c.gi);
		Assert.equals(128, c.bi);
	}

	function testHslGray() {
		var c = Col.fromHsl(0, 0, 0.5);
		Assert.equals(128, c.ri);
		Assert.equals(128, c.gi);
		Assert.equals(128, c.bi);
	}
}
