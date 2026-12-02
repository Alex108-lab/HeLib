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

	/**
		Returns the palette color closest to `target`.
		When `useLab` is `true` the distance is measured in CIE Lab (D65) for better perceptual
		matching; otherwise a plain squared RGB distance is used.
	**/
	public function getClosest(target:Col, useLab:Bool = false):Col {
		if (internalColors.length == 0)
			return target;

		var best = internalColors[0];
		var bestDist:Float = useLab ? labDistance(best, target) : colorDistance(best, target);

		for (i in 1...internalColors.length) {
			var d:Float = useLab ? labDistance(internalColors[i], target) : colorDistance(internalColors[i], target);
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

	static function labDistance(a:Col, b:Col):Float {
		var la = rgbToLab(a);
		var lb = rgbToLab(b);
		var dl = la.l - lb.l;
		var da = la.a - lb.a;
		var db = la.b - lb.b;

		return dl * dl + da * da + db * db;
	}

	static function rgbToLab(c:Col):{l:Float, a:Float, b:Float} {
		var r = srgbToLinear(c.ri);
		var g = srgbToLinear(c.gi);
		var bl = srgbToLinear(c.bi);

		var x = r * 0.4124564 + g * 0.3575761 + bl * 0.1804375;
		var y = r * 0.2126729 + g * 0.7151522 + bl * 0.0721750;
		var z = r * 0.0193339 + g * 0.1191920 + bl * 0.9503041;

		var fx = labF(x / 0.95047);
		var fy = labF(y);
		var fz = labF(z / 1.08883);

		return {
			l: 116 * fy - 16,
			a: 500 * (fx - fy),
			b: 200 * (fy - fz)
		};
	}

	static inline function srgbToLinear(v:Int):Float {
		var c = v / 255;

		return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
	}

	static inline function labF(t:Float):Float
		return t > 0.008856 ? Math.pow(t, 1.0 / 3.0) : 7.787 * t + 16.0 / 116.0;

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
