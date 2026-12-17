package mini;

import mini.Section;

using StringTools;

@:nullSafety(Strict)
class Printer {
	static function printSection(section:Section, ?buf:StringBuf):StringBuf {
		buf ??= new StringBuf();

		final name = section.name;
		if(name != null) buf.add('\n[${name}]');

		for(entry in section.entries) switch entry {
			case Pair(key, val, delimiter): 
				final d = delimiter ?? EQUALS;
				buf.add('\n$key$d${needsQuotes(val) ? quoteValue(val) : val}');
			case Comment(text, variant, isInline): if (isInline) {
				buf.add(' $variant$text');
			} else {
				buf.add('\n$variant$text');
			}
		}

		return buf;
	}

	@:access(mini.Ini)
	public static function print(ini:Ini) {
		final buf = new StringBuf();

		// todo: somehow
		printSection(ini, buf);
		for(section in ini.sections) printSection(section, buf);

		return buf.toString().ltrim();
	}

	/**
	 * Whether `val` would parser differently if printed as-is...
	 */
	static function needsQuotes(val:String):Bool {
		if(val.length==0) return false;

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
		var result = val;
		result.replace('\\', '\\\\').replace('"', '\\"');
		result.replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t');

		return '"' + result + '"';
	}
}
