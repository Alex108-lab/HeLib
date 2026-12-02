package helib.heaps;

import helib.Col;

/**
	A list of colors with helpers to inspect and render them.
**/
class Palette {
	var internalColors:Array<Col> = [];

	public function new() {}

	public var colors(get, never):Array<Col>;

	inline function get_colors():Array<Col>
		return internalColors;

	public var length(get, never):Int;

	inline function get_length():Int
		return internalColors.length;

	public inline function iterator():Iterator<Col>
		return internalColors.iterator();

	public inline function addColor(c:Col):Void
		internalColors.push(c);

	public inline function removeColor(c:Col):Bool
		return internalColors.remove(c);

	public function empty():Void
		internalColors = [];

	public inline function clear():Void
		empty();

	public var black(get, never):Col;

	inline function get_black():Col
		return getClosest(Col.black());

	public var darkGray(get, never):Col;

	inline function get_darkGray():Col
		return getClosest(Col.parseHex("#555555"));

	public var midGray(get, never):Col;

	inline function get_midGray():Col
		return getClosest(Col.parseHex("#888888"));

	public var lightGray(get, never):Col;

	inline function get_lightGray():Col
		return getClosest(Col.parseHex("#CCCCCC"));

	public var white(get, never):Col;

	inline function get_white():Col
		return getClosest(Col.white());

	public function getClosest(target:Col, useLab:Bool = false):Col {
		if (internalColors.length == 0)
			return target;

		var best = internalColors[0];
		var bestDist = colorDistance(best, target);

		for (i in 1...internalColors.length) {
			var d = colorDistance(internalColors[i], target);
			if (d < bestDist) {
				bestDist = d;
				best = internalColors[i];
			}
		}

		return best;
	}

	inline function colorDistance(a:Col, b:Col):Int {
		var dr = a.ri - b.ri;
		var dg = a.gi - b.gi;
		var db = a.bi - b.bi;

		return dr * dr + dg * dg + db * db;
	}

	public static function fromPixels(pixels:hxd.Pixels, eachColorSizePx:Int = 1, allowDuplicates:Bool = false):Palette {
		return fromPixelsRect(pixels, 0, 0, pixels.width, pixels.height, eachColorSizePx, allowDuplicates);
	}

	public static function fromPixelsRect(pixels:hxd.Pixels, fromX:Int, fromY:Int, wid:Int, hei:Int, eachColorSizePx:Int = 1,
			allowDuplicates:Bool = false):Palette {
		var p = new Palette();
		var step = eachColorSizePx < 1 ? 1 : eachColorSizePx;
		var seen = allowDuplicates ? null : new Map<Int, Bool>();

		var y = fromY;
		while (y < fromY + hei) {
			var x = fromX;
			while (x < fromX + wid) {
				var c = Col.fromRGBi((pixels.getPixel(x, y) >> 16) & 0xFF, (pixels.getPixel(x, y) >> 8) & 0xFF, pixels.getPixel(x, y) & 0xFF);

				if (seen == null || !seen.exists(c.toInt() & 0xFFFFFF)) {
					if (seen != null)
						seen.set(c.toInt() & 0xFFFFFF, true);

					p.addColor(c);
				}

				x += step;
			}

			y += step;
		}

		return p;
	}

	public function render(colSizePx:Int = 8, ?parent:h2d.Object):h2d.Flow {
		var size = colSizePx < 1 ? 1 : colSizePx;
		var flow = new h2d.Flow(parent);

		flow.horizontalSpacing = 1;

		for (c in internalColors) {
			var tile = h2d.Tile.fromColor(c.toInt() & 0xFFFFFF, size, size);

			new h2d.Bitmap(tile, flow);
		}

		return flow;
	}

	@:keep public function toString():String
		return "Palette(" + internalColors.length + ")";
}
