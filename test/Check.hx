import helib.Col;
import helib.Cooldown;
import helib.Delayer;
import helib.Ease;
import helib.M;
import helib.Rand;
import helib.data.FixedArray;
import helib.data.Grid;
import helib.data.RandDeck;
import helib.data.RandList;
import helib.geom.Bresenham;
import helib.geom.Geom;
import helib.geom.GridPoint;
import helib.heaps.Palette;
import helib.heaps.Scaler;
import helib.heaps.Sfx;
import helib.heaps.TinyTween;
import helib.heaps.TinyTween.TinyTweenInterpolation;

/**
	Typechecks every module in the library.
**/
class Check {
	static function main() {
		var rng = new Rand(1234);
		var roll = rng.irange(1, 6);
		var label = rng.arrayPick(["a", "b", "c"]);
		var deck = rng.arrayShuffle([1, 2, 3, 4]);
		var chance = rng.pctf(0.25);

		var fps = 60.0;
		var delayer = new Delayer(fps);
		var cooldown = new Cooldown(fps);
		delayer.addS("spawn", function() trace("spawned"), 0.5);
		cooldown.setS("dash", 1.5, true, function() trace("dash ready"));
		delayer.update(1);
		cooldown.update(1);

		var color = Col.fromRGBi(255, 128, 0);
		var hsl = Col.fromHsl(0.1, 0.5, 0.5);
		var mixed = Col.mix(color, hsl, 0.5);
		var gray = Col.parseHex("#888888");
		var curve = Ease.get("outCubic");
		var angle = M.toRad(90);

		var arr = FixedArray.fromArray([1, 2, 3]);
		var grid = new Grid<Int>(4, 4);
		grid.set(1, 1, 5);
		var randDeck = new RandDeck<Int>(null, [1, 2, 3]);
		var randList = new RandList<Int>(null, [1, 2, 3]);
		randList.add(4, 2);

		var point = new GridPoint(1, 2);
		var same = point.equals(new GridPoint(1, 2));
		var overlaps = Geom.rectOverlapsRect(0, 0, 10, 10, 5, 5, 10, 10);
		var line = Bresenham.getThinLine(0, 0, 5, 5);
		var circle = Bresenham.getCircle(0, 0, 3);

		var palette = new Palette();
		palette.addColor(color);
		var closest = palette.getClosest(mixed);

		var scale = Scaler.bestFit_f(100, 100, 800, 600);
		var scaleI = Scaler.bestFit_i(100, 100, 800, 600);
		var fill = Scaler.fill_f(100, 100, 800, 600);

		var tween = new TinyTween(fps);
		tween.applyValue = function(v) angle = v;
		tween.then(function() trace("done"));
		tween.start(0, 1, 1.0, EaseOut);
		tween.update(1);

		var sfx:Sfx = null;
		Sfx.setMasterVolume(0.5);

		trace([
			roll, label, deck, chance, mixed, gray, curve(0.5), angle, same, overlaps,
			line.length, circle.length, arr.allocated, closest, scale, scaleI, fill,
			tween.curValue, sfx
		]);
	}
}
