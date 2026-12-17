package mini.utils;

using Std;

/** currently converts int, float, and bool to strings at compile time to satisfy `set` **/
abstract IniValue(String) to String from String {
	@:from static function fromInt(val:Int):IniValue {
		return val.string();
	}

	@:from static function fromFloat(val:Float):IniValue {
		return val.string();
	}

	@:from static function fromBool(val:Bool):IniValue {
		return val ? "true" : "false";
	}
}
