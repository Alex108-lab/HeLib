package game;

import lib.M;
import hxd.res.DefaultFont;

class Main extends hxd.App {
	override function init() {
		super.init();

		var tf = new h2d.Text(DefaultFont.get(), s2d);
		tf.text = Std.string(M.toRad(90));
	}

	static function main() {
		new Main();
	}
}
