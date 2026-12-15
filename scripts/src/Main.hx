package;

import sys.io.File;
import mini.Ini;

class Main {
	static function main():Void {
		haxe.Log.trace = (str:Dynamic, ?_:haxe.PosInfos) -> { // remove posInfos formatting
			#if js
			if (js.Syntax.typeof(untyped console) != "undefined" && (untyped console).log != null)
				(untyped console).log(str);
			#elseif lua
			untyped __define_feature__("use._hx_print", _hx_print(str));
			#elseif sys
			Sys.println(str);
			#else
			throw new haxe.exceptions.NotImplementedException()
			#end
		}

		final time:Float = haxe.Timer.stamp();
		trace('<---------------------- Testing ---------------------->\n');

	
		final ini = Ini.parse(File.getContent('./resources/testing_long.ini'));
		trace(ini.get('hewwo'));
		final sec = ini.section('General');
		trace(sec.get('welcome_message'));
		trace(ini.sections);

		trace('--');
		trace(mini.Printer.print(ini));
		trace('--');
		final timeTaken:Float = (haxe.Timer.stamp() - time)*1000;
		trace('Finished in $timeTaken seconds!\nAll tests passed!\n');
	}
}
