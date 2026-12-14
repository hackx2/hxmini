package tests;

import mini.Lexer;
import haxe.Resource;

final class Long extends Test {
	@:noCompletion override function test():Null<Bool> {
		final ini = Parser.parse(Lexer.tokenize(Resource.getString("testing_long_ini"), LexerFlags.DEFAULT));
		for (section in ini.elements()) {
			switch(section.nodeType){
				case Comment(_):
					trace(section.nodeType.getParameters()[0]);
					continue;
				default: // do nothing...
			}
			trace('[${section.nodeName}]');

			var i = 0;
			for (key in section.keys()) {
				trace('${key.nodeName} = ${section.get(key.nodeName)}');
				i++;
			}

			if (i > 1)
				trace('');

			for (child in section.find(node -> node.nodeName == "welcome_message")) {
				trace("FOUND IT: " + child.nodeValue);
			}
		}

		return !super.test();
	}
}
