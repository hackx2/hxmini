package mini;

import haxe.extern.EitherType;
import mini.Lexer.CommentVariant;
import mini.Parser;
import mini.utils.ConfigFlags;

using StringTools;

@:nullSafety(Strict)
class Ini extends Section {
	public var sections:Array<Section> = [];

	public function new() super(null);

	/** Returns the section with the given `name` **/
	public function section(name:String):Null<Section> {
		for (i in sections) if (i.name == name) return i;
		return null;
	}

	/** Add a section with the `name` **/
	public function addSection(name:String):Section { // ? optional inline comment?
		final s = new Section(name);
		sections.push(s);
		return s;
	}

	/** Remove a section using `name` **/
	public function removeSection(name:String):Bool {
		final s = section(name);
		return s != null && sections.remove(s);
	}

	/** Check if a section exists **/
	public function hasSection(name:String):Bool {
		return section(name) != null;
	}

	// Parsing and printing...

	override public function toString():String return Printer.print(this);

	public static function parse(text:String, ?flags:ConfigFlags) {
		return Parser.parse(text, flags);
	}

	public static function stringify(ini:Ini, quoteStrings:Bool = false):String {
		return Printer.print(ini, quoteStrings);
	}
}
