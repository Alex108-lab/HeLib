package helib.heaps;

import helib.M;
import helib.Ease;

enum abstract TinyTweenInterpolation(Int) to Int {
	var Linear;
	var EaseIn;
	var EaseOut;
	var EaseInOut;
}

/**
	Single-value frame-based tween.
**/
class TinyTween {
	public var fps(default, null):Float;
	public var curValue:Float = 0;
	public var durationS:Float = 0;
	public var interp:TinyTweenInterpolation = EaseInOut;

	public dynamic function applyValue(v:Float):Void {}

	public dynamic function onValueApplied(v:Float):Void {}

	public dynamic function onCompleteOnce():Void {}

	var from:Float = 0;
	var to:Float = 0;
	var elapsedS:Float = 0;
	var running:Bool = false;

	public function new(fps:Float)
		this.fps = fps <= 0 ? 60 : fps;

	public function reset():Void {
		from = to = curValue = elapsedS = 0;
		running = false;
	}

	public inline function hasAnyValue():Bool
		return running;

	public inline function isComplete():Bool
		return !running && elapsedS >= durationS;

	public inline function isCurrentlyRunning():Bool
		return running;

	public inline function getElapsedRatio():Float
		return durationS <= 0 ? 1 : M.fclamp(elapsedS / durationS, 0, 1);

	public function start(from:Float, to:Float, durationS:Float, interp:TinyTweenInterpolation = EaseInOut, continueExisting:Bool = true):Void {
		if (continueExisting && running)
			from = curValue;

		this.from = from;
		this.to = to;
		this.durationS = durationS < 0 ? 0 : durationS;
		this.interp = interp;

		elapsedS = 0;
		running = true;
		curValue = from;

		applyValue(curValue);
		onValueApplied(curValue);
	}

	public inline function restartFrom(from:Float):Void
		start(from, to, durationS, interp, false);

	public inline function then(cb:Void->Void):Void
		onCompleteOnce = cb;

	public function update(tmod:Float):Bool {
		if (!running)
			return false;

		elapsedS += tmod / fps;

		var ratio = durationS <= 0 ? 1 : M.fclamp(elapsedS / durationS, 0, 1);

		curValue = M.lerp(from, to, curve(ratio));

		applyValue(curValue);
		onValueApplied(curValue);

		if (ratio >= 1) {
			running = false;

			var cb = onCompleteOnce;

			onCompleteOnce = null;

			if (cb != null)
				cb();
		}

		return running;
	}

	inline function curve(t:Float):Float {
		if (interp == Linear)
			return Ease.linear(t);

		if (interp == EaseIn)
			return Ease.inCubic(t);

		if (interp == EaseOut)
			return Ease.outCubic(t);

		return Ease.inOutCubic(t);
	}
}
