package mini;

import mini.utils.Tools;
using StringTools;

@:nullSafety(Strict)
class Printer {
	/**
	 * Mirror of `Printer.serialize(x)`
	 * @param doc The given `Ini` document.
	 * @return Serialized `Ini` document, expressed as a string.
	 */
	@:noUsing static public function print(doc:Ini):String {
		return Printer.serialize(doc);
	}

	/**
	 * Mirror of `Printer.serialize(x)`
	 * @param doc The given `Ini` document.
	 * @return Serialized `Ini` document, expressed as a string.
	 */
	@:noUsing static public function stringify(doc:Ini):String {
		return Printer.serialize(doc);
	}
	
	@:noUsing static public function serialize(doc:Ini):String {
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
}
