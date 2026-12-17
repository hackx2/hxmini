package mini;

import mini.Section;

using StringTools;

@:nullSafety(Strict)
class Printer {
	@:access(mini.Ini)
	public static function print(ini:Ini) {
		final buf = new StringBuf();

		function __handleEntires(section:Section):Void {
			final sectionName = section.name;
			if(sectionName != null) buf.add('\n[${sectionName}]');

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
		}

		// todo: somehow
		__handleEntires(ini);
		for(section in ini.sections) __handleEntires(section);

		return buf.toString().ltrim();
	}

	/**
	 * Whether `val` would parser differently if printed as-is...
	 */
	static function needsQuotes(val:String) {
		if(val.length==0) return false;

		final first = val.fastCodeAt(0);

		return first == '"'.code || first == "'".code
		|| val.contains('\n') || val.contains('\r') || val != val.trim()
		|| val.contains(' ;') || val.contains(' #')
		|| val.contains('\t;') || val.contains('\t#');
	}

	static function quoteValue(val:String) {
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
