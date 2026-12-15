package mini;

import mini.Ini.Section;
import haxe.zip.Entry;
import mini.utils.Tools;
using StringTools;

//@:nullSafety(Strict)
class Printer {

	static function isMultiline(val:String) {
		return val.contains('\n') || val.contains('\r') || val != val.trim() 
		|| val.contains(' ;') || val.contains(' #')
		|| val.contains('\t;') || val.contains('\t#');
	}

	static function quoteValue(val:String) {
		if(!val.contains('"""') && !val.contains('\\')) return '"""$val"""';
		if(!val.contains("'''")) return "'''" + val + "'''";
		// this is only valid whenever the RAW_VALUES flag is disabled
		return '"""' + val.replace('\\', '\\\\').replace('"', '\\"') + '"""';
	}

	@:access(mini.Ini)
	public static function print(ini:Ini) {
		final buf = new StringBuf();

		function __handleEntry(section:Section) {
			final sectionName = section.name;
			if(sectionName != null) buf.add('\n[${sectionName}]');

			for(entry in section.entries) switch entry {
				case Pair(key, val): if(isMultiline(val)) {
					buf.add('\n$key=${quoteValue(val)}');
				} else {
					buf.add('\n$key=$val');
				}
				case Comment(text, variant, isInline): if (isInline) {
					buf.add(' $variant$text');
				} else {
					buf.add('\n$variant$text');
				}
			}
		}

		// todo: somehow
		__handleEntry(ini.root);
		for(section in ini.sections) __handleEntry(section);

		return buf.toString();
	}
}
