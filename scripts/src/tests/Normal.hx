package tests;

import mini.Lexer;
import haxe.Resource;

final class Normal extends Test {
	@:noCompletion override function test():Null<Bool> {
		final tokens = Lexer.tokenize(Resource.getString('testing_ini'));
		final ini:Ini = Parser.parse(tokens);
		trace(ini.get('hai'));
		final main:Ini = ini.elementsNamed("Main").next();
		trace('[Global]');
		trace(main.get('hello'));
		trace(main.get('name'));
		trace(main.get('meows'));
		trace('"${main.get('multiline')}"');

		final general:Ini = ini.elementsNamed("$General").next();
		trace('[General]');
		trace(general.get("version"));
		trace(general.get("theme"));

		return !super.test();
	}
}
