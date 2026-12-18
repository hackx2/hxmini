package mini;

import mini.Lexer.DelimiterType;
import haxe.extern.EitherType;
import mini.Lexer.CommentVariant;
import mini.Parser.Entry;
import mini.utils.IniValue;

using StringTools;

// TODO: improve this somehow
@:nullSafety(Strict)
class Section {
	public var name:Null<String>;
	public var entries:Array<Entry> = [];

	public function new(?name:String) this.name = name;

	public function set(key:String, value:IniValue, ?delimiter:DelimiterType) {
		// change an already existing pair
		var i = entries.length - 1;
		while (i >= 0) {
			switch entries[i] {
				case Pair(k, _, existingDelimiter) if (k == key):
					entries[i] = Pair(key, value, delimiter ?? existingDelimiter);
					return this;
				default:
			}
			i--;
		}

		// push a new pair if one doesn't already exist
		entries.push(Pair(key, value, delimiter ?? EQUALS));

		return this;
	}

	public function get(key:String):Null<String> {
		var i = entries.length - 1; // loop backwards
		while (i >= 0) {
			switch entries[i] {
				case Pair(k, val, _) if(k == key): return val;
				default: // do nothin' twin <3
			}
			i--;
		}
		return null;
	}

	// ? Do i add a `default` parameter to these?
	// I would be used as a kind of "fallback" whenever
	// the switch lands on the `default` case.

	// TODO: let you change the truthy/falsy cases... 
	public function getBoolean(key:String):Null<Bool> {
		final val = get(key);
		if (val == null) return null;
		return switch val.toLowerCase().trim() {
			case 'yes' | 'y' | 'true' | '1': true;
			case 'no' | 'n' | 'false' | '0': false;
			default: null;
		}
	}

	public function getInt(key:String):Null<Int> {
		final val = get(key);
		return (val == null ? null : Std.parseInt(val));
	}

	public function getFloat(key:String):Null<Float> {
		final val = get(key);
		if(val == null) return null;

		// ? should we just return NaN, if NaN?
		final float = Std.parseFloat(val);
		if(Math.isNaN(float)) return null;

		return float;
	}

	public function has(key:String):Bool {
		var i = entries.length-1;
		while (i >= 0) {
			switch entries[i] {
				case Pair(k, _, _) if (key == k): return true;
				default:
			}
			i--;
		}
		return false;
	}

	public function comment(text:String, variant:CommentVariant = SEMICOLON, ?isInline:Bool):Entry {
		final comment = Comment(text, variant, isInline ?? false);
		entries.push(comment);
		return comment;
	}

	public function newline():Void {
		entries.push(Newline);
	}

	public function remove(key:String):Bool {
		var removed = false;

		var i = entries.length - 1;
		while (i >= 0) {
			switch entries[i] {
				case Pair(k, _, _) if (k == key):
					__removeAt(i);
					removed = true;
				default:
			}
			i--;
		}

		return removed;
	}

	public function removeEntry(entry:Entry):Bool {
		final i = entries.indexOf(entry);
		if (i == -1) return false;
		__removeAt(i);
		return true;
	}

	public function toString() return Printer.printSection(this).toString();

	// deletes the entry at `i`, and if the entry is a key-value pair,
	// remove any inline comments attached to it.
	@:noCompletion inline function __removeAt(i:Int):Void {
		final index = i + 1;

		if (entries[i].match(Pair(_, _, _)) && index < entries.length) switch entries[index] {
			case Comment(_, _, true): entries.splice(index, 1);
			default: // yes, do nothing ^w^
		}

		entries.splice(i, 1);
	}
}