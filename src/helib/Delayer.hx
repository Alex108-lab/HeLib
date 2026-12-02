package helib;

private typedef DelayTask = {
	var id:Null<String>;
	var frames:Float;
	var cb:Void->Void;
}

/**
	Frame-based delayed callbacks.
**/
class Delayer {
	public var baseFps(default, null):Float;

	var tasks:Array<DelayTask> = [];

	public function new(fps:Float)
		baseFps = fps <= 0 ? 60 : fps;

	public inline function msToFrames(ms:Float):Float
		return ms * baseFps / 1000;

	public inline function secToFrames(s:Float):Float
		return s * baseFps;

	public function addF(?id:String, cb:Void->Void, frames:Float):Void {
		if (cb == null || frames < 0)
			return;

		tasks.push({id: id, frames: frames, cb: cb});
	}

	public inline function addS(?id:String, cb:Void->Void, sec:Float):Void
		addF(id, cb, secToFrames(sec));

	public inline function addMs(?id:String, cb:Void->Void, ms:Float):Void
		addF(id, cb, msToFrames(ms));

	public inline function nextFrame(cb:Void->Void):Void
		addF(null, cb, 0);

	public function cancelById(id:String):Void {
		var i = tasks.length;
		while (i-- > 0)
			if (tasks[i].id == id)
				tasks.splice(i, 1);
	}

	public function runImmediately(id:String):Void {
		var run:Array<Void->Void> = null;
		var i = tasks.length;

		while (i-- > 0) {
			if (tasks[i].id == id) {
				if (run == null)
					run = [];

				run.push(tasks[i].cb);
				tasks.splice(i, 1);
			}
		}

		if (run != null)
			for (cb in run)
				cb();
	}

	public function hasId(id:String):Bool {
		for (t in tasks)
			if (t.id == id)
				return true;

		return false;
	}

	public inline function hasAny():Bool
		return tasks.length > 0;

	public function cancelEverything():Void
		tasks = [];

	public function completeEverything():Void {
		var list = tasks;

		tasks = [];

		for (t in list)
			t.cb();
	}

	public function update(tmod:Float):Void {
		var i = tasks.length;
		while (i-- > 0) {
			var t = tasks[i];
			t.frames -= tmod;

			if (t.frames <= 0) {
				tasks.splice(i, 1);
				t.cb();
			}
		}
	}

	public function dispose():Void
		tasks = [];
}
