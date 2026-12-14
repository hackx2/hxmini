package mini.utils;

using StringTools;

/**
 * matter.ini's utility class.
 * 
 * This class contains all methods / variables utilized by matter.ini
 */
final class Tools {
	/**
	 * Wraps multiline strings.
	 * @param b given string
	 * @return wrapped string.
	 */
	@:noUsing public inline static function wrapMultiline(b:String):String {
		if (b == null) return "";

		var needsQuotes:Bool = false;

		// Check whether it contains any special characters
		for (i in 0...b.length) {
			final code:Int = b.charCodeAt(i);
			if (code == '\n'.code || code == ' '.code || code == '"'.code || code == "'".code) {
				needsQuotes = true;
				break;
			}
		}

		if (needsQuotes) {
			final escaped:String = b.replace("\"", "\\\"");
			return '"${escaped}"';
		}

		return b;
	}
}
