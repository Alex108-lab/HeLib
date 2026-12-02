package helib;

/**
	Frame-based cooldown timers identified by string keys.
**/
class Cooldown {
	/**
		Maximum number of active cooldown entries. When the limit is reached, new keys are ignored.
		Values `<= 0` disable the limit.
	**/
	public static var DEFAULT_COUNT_LIMIT:Int = 512;

	public var baseFps(default, null):Float;

	var entries:Map<String, CooldownEntry> = new Map();
	var total:Int = 0;

	public function new(fps:Float)
		baseFps = fps <= 0 ? 60 : fps;

	public inline function msToFrames(ms:Float):Float
		return ms * baseFps / 1000;

	public inline function secToFrames(s:Float):Float
		return s * baseFps;

	public inline function count():Int
		return total;

	public function reset():Void {
		entries.clear();
		total = 0;
	}

	public inline function has(k:String):Bool {
		var e = entries.get(k);

		return e != null && e.frames > 0;
	}

	public inline function hasSetS(k:String, s:Float):Bool
		return hasSetF(k, secToFrames(s));

	public inline function hasSetMs(k:String, ms:Float):Bool
		return hasSetF(k, msToFrames(ms));

	public inline function hasSetF(k:String, frames:Float):Bool {
		var e = entries.get(k);

		return e != null && e.frames >= frames;
	}

	public function unset(k:String):Void {
		if (entries.exists(k)) {
			entries.remove(k);
			total--;
		}
	}

	public inline function getS(k:String):Float
		return getF(k) / baseFps;

	public inline function getMs(k:String):Float
		return getF(k) * 1000 / baseFps;

	public inline function getF(k:String):Float {
		var e = entries.get(k);

		return e == null ? 0 : e.frames;
	}

	public inline function getInitialValueF(k:String):Float {
		var e = entries.get(k);

		return e == null ? 0 : e.initial;
	}

	public inline function getRatio(k:String):Float {
		var e = entries.get(k);
		if (e == null || e.initial <= 0)
			return 0;

		return e.frames / e.initial;
	}

	public function setF(k:String, frames:Float, allowLower:Bool = true, ?onComplete:Void->Void):Void {
		if (frames <= 0)
			return;

		var e = entries.get(k);
		if (e == null) {
			if (DEFAULT_COUNT_LIMIT > 0 && total >= DEFAULT_COUNT_LIMIT)
				return;

			e = new CooldownEntry();
			entries.set(k, e);
			total++;
		}

		if (allowLower || frames > e.frames) {
			e.frames = frames;

			if (frames > e.initial)
				e.initial = frames;
		}

		if (onComplete != null)
			e.callbacks.push(onComplete);
	}

	public inline function setS(k:String, s:Float, allowLower:Bool = true, ?onComplete:Void->Void):Void
		setF(k, secToFrames(s), allowLower, onComplete);

	public inline function setMs(k:String, ms:Float, allowLower:Bool = true, ?onComplete:Void->Void):Void
		setF(k, msToFrames(ms), allowLower, onComplete);

	public function onComplete(k:String, cb:Void->Void):Void {
		var e = entries.get(k);
		if (e != null && e.frames > 0)
			e.callbacks.push(cb);
	}

	public function update(tmod:Float):Void {
		if (total == 0)
			return;

		var done:Array<String> = null;

		for (k in entries.keys()) {
			var e = entries.get(k);

			if (e == null)
				continue;

			e.frames -= tmod;
			if (e.frames <= 0) {
				if (done == null)
					done = [];

				done.push(k);
			}
		}

		if (done != null) {
			for (k in done) {
				var e = entries.get(k);

				if (e == null)
					continue;

				entries.remove(k);
				total--;

				var cbs = e.callbacks;

				e.callbacks = [];

				for (cb in cbs)
					cb();
			}
		}
	}

	public function dispose():Void {
		entries.clear();
		total = 0;
	}
}

class CooldownEntry {
	public var frames:Float = 0;
	public var initial:Float = 0;
	public var callbacks:Array<Void->Void> = [];

	public function new() {}
}
