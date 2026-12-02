package helib.heaps;

import helib.M;

/**
	Small wrapper around a sound resource with volume/group/pause helpers.
**/
class Sfx {
	public static var masterVolume:Float = 1;
	static var groupVolumes:Map<Int, Float> = new Map();
	static var active:Array<Sfx> = [];

	public var sound(default, null):hxd.res.Sound;
	public var groupId:Int = 0;
	public var customIdentifier:Null<String>;
	public var onEnd:Null<Void->Void>;

	public var volume(default, set):Float = 1;

	var channel:Null<hxd.snd.Channel>;
	var paused:Bool = false;

	public function new(sound:hxd.res.Sound)
		this.sound = sound;

	function set_volume(v:Float):Float {
		volume = M.fclamp(v, 0, 1);

		applyVolume();

		return volume;
	}

	public var baseDurationS(get, never):Float;

	function get_baseDurationS():Float {
		if (sound == null)
			return 0;
		try {
			return sound.getData().duration;
		} catch (e:Dynamic) {
			return 0;
		}
	}

	public static function setGroupVolume(id:Int, v:Float):Void {
		groupVolumes.set(id, M.fclamp(v, 0, 1));

		for (s in active)
			if (s.groupId == id)
				s.applyVolume();
	}

	public static function getGroupVolume(id:Int):Float
		return groupVolumes.exists(id) ? groupVolumes.get(id) : 1;

	public static function setMasterVolume(v:Float):Void {
		masterVolume = M.fclamp(v, 0, 1);

		for (s in active)
			s.applyVolume();
	}

	function finalVolume():Float
		return M.fclamp(volume * masterVolume * getGroupVolume(groupId), 0, 1);

	function applyVolume():Void {
		if (channel != null)
			channel.volume = finalVolume();
	}

	public function play(loop:Bool = false, ?vol:Float):Sfx {
		if (vol != null)
			volume = vol;

		if (sound == null)
			return this;

		stop();

		var c:Null<hxd.snd.Channel> = try {
			sound.play(loop, finalVolume());
		} catch (e:Dynamic) {
			null;
		}

		if (c != null) {
			channel = c;
			paused = false;

			c.onEnd = function() {
				channel = null;
				active.remove(this);

				var cb = onEnd;
				if (cb != null)
					cb();
			};

			active.push(this);
		}

		return this;
	}

	public function stop():Void {
		if (channel != null) {
			channel.stop();
			channel = null;
		}

		paused = false;
		active.remove(this);
	}

	public function pause():Void {
		if (channel != null) {
			channel.pause = true;
			paused = true;
		}
	}

	public function resume():Void {
		if (channel != null) {
			channel.pause = false;
			paused = false;
		}
	}

	public inline function isPaused():Bool
		return paused;

	public inline function isCurrentlyPlaying():Bool
		return channel != null;

	public function togglePlayStop(loop:Bool = false, ?vol:Float):Bool {
		if (isCurrentlyPlaying()) {
			stop();

			return false;
		}

		play(loop, vol);

		return true;
	}

	public function togglePlayPause():Bool {
		if (channel == null)
			return false;

		if (paused) {
			resume();

			return true;
		}

		pause();

		return false;
	}

	public function fadeTo(targetVol:Float, time:Float):Sfx {
		if (channel != null)
			channel.fadeTo(M.fclamp(targetVol, 0, 1), time);

		return this;
	}

	public function dispose():Void {
		stop();

		onEnd = null;
		sound = null;
	}

	@:keep public function toString():String {
		return "Sfx" + (customIdentifier != null ? "." + customIdentifier : "") + (sound == null ? "" : "[" + sound.entry.path + "]");
	}
}
