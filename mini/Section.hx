package mini;

import haxe.extern.EitherType;
import mini.Lexer.CommentVariant;
import mini.Parser.Entry;

using StringTools;

class Section {
	public var name:Null<String>;
	public var entries:Array<Entry> = [];

	public function new(?name:String) {
		this.name = name;
	}

	public function set(key:String, value:String) {
		// change an already existing pair
		var i = entries.length - 1;
		while (i >= 0) {
			switch entries[i] {
				case Pair(k, _) if (k == key):
					entries[i] = Pair(key, value);
					return this;
				default:
			}
			i--;
		}

		// push a new pair if one doesn't already exist
		entries.push(Pair(key, value));

        return this;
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

    public function getBoolean(key:String, _default:Bool = false):Bool {
        final val = get(key);
		if (val == null) return _default;
		return switch val.toLowerCase().trim() {
			case 'ok' | 'yes' | 'y' | 'true' | 'yuh uh': true;
			case 'bad' | 'no' | 'n' | 'false' | 'nuh uh': false;
			default: _default;
		}
    }

    public function getInt() {
		// TODO: implement
	}

	public function getFloat() {
		// TODO: implement
	}

	public function has(key:String):Bool {
		return get(key) != null;
	}

	public function comment(text:String, variant:CommentVariant = SEMICOLON, ?isInline:Bool):Entry {
		final comment = Comment(text, variant, isInline ?? false);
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

    public function remove(key:String):Bool {
        final lengthPrior = entries.length;

        entries = entries.filter(e -> switch e {
            case Pair(k, _): k != key;
            default: true;
        });

        return entries.length != lengthPrior;
    }

	public function removeEntry(key:Entry):Bool {
		return entries.remove(key);
	}
}