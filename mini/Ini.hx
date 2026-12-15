package mini;

import haxe.extern.EitherType;
import mini.Lexer.CommentVariant;
import mini.Parser;
import mini.Lexer.LexerFlags;

class Section {
	public var name:Null<String>;
	public var entries:Array<Entry> = [];

	public function new(?name:String) {
		this.name = name;
	}

	public function set(key:String, value:String):Void {
		// change an already existing pair
		var i = entries.length - 1;
		while (i >= 0) {
			switch entries[i] {
				case Pair(k, _) if (k == key):
					entries[i] = Pair(key, value);
					return;
				default:
			}
			i--;
		}

		// push a new pair if one doesn't already exist
		entries.push(Pair(key, value));
	}

	public function get(key:String):Null<String> {
		var i = entries.length - 1; // loop backwards
		while (i >= 0) {
			switch entries[i] {
				case Pair(k, val) if(k == key): return val;
				default: // do nothin' twin <3
			}
			i--;
		}
		return null;
	}

	public function has(key:String):Bool {
		return get(key) != null;
	}


	public function comment(text:String, variant:CommentVariant = SEMICOLON):Entry {
		final comment = Comment(text, variant);
		entries.push(comment);
		return comment;
	}

	public function keys():Array<String> {
		final out:Array<String> = [];
		for (e in entries) switch e {
			case Pair(k, _): out.push(k);
			default:
		}
		return out;
	}

	public function remove(key:EitherType<String, Entry>) {
		if(key is String) {
			final lengthPrior = entries.length;

			entries = entries.filter(e -> switch e {
				case Pair(k, _): k != key;
				default: true;
			});

			return entries.length != lengthPrior;
		}

		return entries.remove(key);
	}
}

class Ini {
	/** The **root** section... Everything at the top of the file that lacks a header. **/
	var root:Section = new Section();

	public var sections:Array<Section> = [];

	public function new() {}

	// public instance-based api

	public function toString():String {
		return Printer.print(this);
	}

	/** Returns the first section with the given `name`, or null **/
	public function section(name:String):Null<Section> {
		for (i in sections) {
			if (i.name == name) {
				return i;
			}
		}
		return null;
	}

	public function get(key):Null<String> {
		return root.get(key);
	}

	public function set(key:String, value:String):Void {
		root.set(key, value);
	}

	public function comment(text:String, variant:CommentVariant = SEMICOLON) {
		return root.comment(text, variant);
	}

	public function remove(entry:Entry) {
		return root.remove(entry);
	}

	// static api

	public static function parse(text:String, ?flags:LexerFlags) {
		return Parser.parse(text, flags);
	}

	public static function stringify(ini:Ini):String {
		return Printer.print(ini);
	}
}
