package mini;

import mini.Section;

using StringTools;

@:nullSafety(Strict)
class Printer {	
	@:access(mini.Ini)
	public static function print(ini:Ini, quoteStrings:Bool = false) {
		final buf = printSection(ini, null, quoteStrings);
		for(section in ini.sections) printSection(section, buf, quoteStrings);
		return buf.toString().ltrim();
	}

	public static function printSection(section:Section, ?buf:StringBuf, quoteStrings:Bool = false):StringBuf {
		buf ??= new StringBuf();

		final name = section.name;
		if(name != null) buf.add('\n[${name}]');

		for(entry in section.entries) switch entry {
			case Pair(key, val, delimiter): 
				final d = delimiter ?? EQUALS;
				final doQuote:Bool = needsQuotes(val) || (quoteStrings && isPlainString(val));
				buf.add('\n$key$d${doQuote ? quoteValue(val) : val}');
			case Comment(text, variant, isInline): if (isInline) {
				buf.add(' $variant$text');
			} else {
				buf.add('\n$variant$text');
			}
			case Newline: buf.add('\n');
		}

		return buf;
	}

	static function isPlainString(val:String):Bool {
		final float = Std.parseFloat(val);
		return Math.isNaN(float) || Std.string(float) != val;
	}

	/**
	 * Whether `val` would parser differently if printed as-is...
	 */
	static function needsQuotes(val:String):Bool {
		if(val.length == 0) return false;

		final first = val.fastCodeAt(0);
		return first == '"'.code || first == "'".code
		|| val.contains('\n') || val.contains('\r') || val != val.trim()
		|| val.contains(' ;') || val.contains(' #')
		|| val.contains('\t;') || val.contains('\t#');
	}

	static function quoteValue(val:String):String {
		final isMultiline = val.contains('\n') || val.contains('\r');

		if(!isMultiline) {
			if(!val.contains('\\') && !val.contains('"')) return '"$val"';
			if(!val.contains("'")) return "'"+val+"'";
		} else {
			if(!val.contains('\\') && !val.contains('"""') && !val.endsWith('"')) return '"""$val"""';
			if(!val.contains("'''") && !val.endsWith("'")) return "'''"+val+"'''";
		}
		

		// TODO: improve this somehow
		var result = val.replace('\\', '\\\\').replace('"', '\\"')
		.replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t');

		return '"' + result + '"';
	}
}
