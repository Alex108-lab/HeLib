package tests;

import helib.data.FixedArray;
import helib.data.Grid;
import helib.data.RandDeck;
import helib.data.RandList;
import utest.Assert;

class TestData extends utest.Test {
	function testFixedArray() {
		var a = new FixedArray<Int>(null, 3);
		Assert.isTrue(a.push(1));
		Assert.isTrue(a.push(2));
		Assert.isTrue(a.push(3));
		Assert.equals(3, a.allocated);
		Assert.equals(2, a.get(1));
		Assert.isFalse(a.push(4));

		a.enableAutoExpand(2);
		Assert.isTrue(a.push(4));
		Assert.equals(4, a.allocated);
		Assert.equals(1, a.get(0));
		Assert.equals(4, a.get(3));
	}

	function testFixedArrayPreserveOrder() {
		var a = new FixedArray<Int>(null, 3);
		a.push(1);
		a.push(2);
		a.push(3);
		a.preserveOrder = true;
		a.removeIndex(1);
		Assert.equals(2, a.allocated);
		Assert.equals(1, a.get(0));
		Assert.equals(3, a.get(1));
	}

	function testGrid() {
		var g = new Grid<Int>(3, 2);
		g.set(1, 1, 42);

		Assert.equals(42, g.get(1, 1));
		Assert.isTrue(g.isValid(0, 0));
		Assert.isFalse(g.isValid(3, 0));

		var count = 0;
		for (v in g)
			if (v != null)
				count++;
		Assert.equals(1, count);
	}

	function testRandDeck() {
		var deck = new RandDeck<Int>(function(n:Int) return 0, [1, 2, 3]);
		deck.autoShuffle = false;

		var drawn = [deck.draw(), deck.draw(), deck.draw()];
		drawn.sort(function(a, b) return a - b);
		Assert.equals("1,2,3", drawn.join(","));
		Assert.isNull(deck.draw());
	}

	function testRandList() {
		var list = new RandList<Int>(function(n:Int) return 0, [1, 2, 3]);
		Assert.equals(3, list.length);
		Assert.isTrue(list.contains(2));
		Assert.isTrue(list.remove(2));
		Assert.isFalse(list.contains(2));
		Assert.notNull(list.draw());
	}
}
