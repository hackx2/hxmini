package mini;

import mini.Ini.Section;
import haxe.zip.Entry;
import mini.utils.Tools;
using StringTools;

//@:nullSafety(Strict)
class Printer {
	@:access(mini.Ini)
	public static function print(ini:Ini) {
		final buf = new StringBuf();

		function __handleEntry(section:Section) {
			final sectionName = section.name;
			if(sectionName != null) buf.add('[${sectionName}]\n');

			for(entry in section.entries) switch entry {
				case Pair(key, val, multiLine):
					buf.add('$key=${val.contains('\n') ?'"""${val}"""' : val}\n');
				case Comment(text, variant):
					buf.add('$variant $text\n');
			}
		}

		// todo: somehow
		__handleEntry(ini.root);
		for(section in ini.sections) __handleEntry(section);

		return buf.toString();
	}
/*	@:noUsing static public function print(doc:Ini):String {
		//
		final stringBuffer:StringBuf = new StringBuf();

		for (c in doc.children) {
			switch c.nodeType {
				case Section:
					stringBuffer.add('[${c.nodeName}]');
					stringBuffer.add('\n');
					for (kv in c.children) {
						switch kv.nodeType {
							case KeyValue:
								stringBuffer.add(kv.nodeName + "=");
								@:nullSafety(Off) stringBuffer.add(Tools.wrapMultiline(kv.nodeValue ?? ''));
								stringBuffer.add("\n");
							case Comment(t):
								stringBuffer.add('$t ' + kv.nodeValue);
								stringBuffer.add("\n");
							default:
						}
					}
					stringBuffer.add("\n");
				case Comment(t):
					stringBuffer.add('$t ' + c.nodeValue);
					stringBuffer.add("\n");
				case KeyValue:
					stringBuffer.add(c.nodeName + "=");
					@:nullSafety(Off) stringBuffer.add(Tools.wrapMultiline((c.nodeValue ?? '')));
					stringBuffer.add("\n");
				case DangerousInner(dangerous):
					stringBuffer.add(dangerous);
					stringBuffer.add("\n");
				default: // theoretically, this isn't possible, so it's kinda useless...
			}
		}

		return stringBuffer.toString();
	}
*/}
