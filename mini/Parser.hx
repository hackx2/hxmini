package mini;

import mini.Lexer.DelimiterType;
import mini.Lexer.CommentVariant;
import mini.utils.ConfigFlags;
import haxe.extern.EitherType;
import mini.Lexer.Token;
import mini.utils.Error;
import mini.Ini;

using StringTools;

enum Entry {
	// key-value pair (e.g. key(=/:)value)
	Pair(key:String, val:String, ?delimiter:DelimiterType);
	// (;/#) comment!!!
	Comment(text:String, variant:CommentVariant, isInline:Bool);
}

@:nullSafety(Strict)
class Parser {
	public var tokens:Array<Token>;
	public var pos:Int = 0;
	public var line:Int = 1;

	public function new(tokens:Array<Token>) : Void  this.tokens = tokens;

	@:access(mini.Ini)
	public function parseIni():Ini {
		final doc = new Ini();
		var current:Section = doc;

		while (peek() != Eof) {
			switch peek() {
				case SectionStart:
					current = parseSection();
					doc.sections.push(current);
				case Key(_):
					current.entries.push(parseKeyValue());
				case Comment(text, variant, isInline):
					next();
					current.entries.push(Comment(text, variant, isInline));
				case Newline: next();
				case Eof: break;
				default: throw new Error(ECustom("Unexpected token at line " + line + ": " + Std.string(peek())));
			}
		}

		return doc;
	}

	function parseSection():Section {
		expect(SectionStart);

		final name = switch next() {
			case SectionName(name) | Key(name): name;
			default: throw new Error(ECustom('Expected section name at line $line'));
		}

		expect(SectionEnd);
		return new Section(name);
	}

	function parseKeyValue():Entry {
		final key = switch next() {
			case Key(s): s;
			default: throw new Error(ECustom('Expected key at line $line'));
		}

		// `EQUALS` is just a placeholder... `expects` compares index rather than comparing directly
		expect(Delimiter(EQUALS));

		final delimiter:DelimiterType = switch peek(-1) {
			case Delimiter(type): type;
			default: throw new Error(ECustom('unreachable'));
		}

		final value = switch next() {
			case Value(s) | Key(s): s;
			default: throw new Error(ECustom('Expected value after key $key at line $line'));
		}

		return Pair(key, value, delimiter);
	}

	// ---

	inline function peek(?offset:Int = 0):Token { // -w-
		offset ??= 0;
		final position:Int = pos + offset;
		return position < tokens.length ? tokens[position] : Eof;
	}

	inline function next():Token {
		if (pos >= tokens.length) throw new Error(ECustom("Unexpected end of input at line " + line));
		final token:Token = tokens[pos++];
		if (token == Newline) line++;
		return token;
	}

	inline function expect(expected:Token):Void {
		final token:Token = next();
		if (Type.enumIndex(token) != Type.enumIndex(expected)) { // mrrp~
			final expected = Type.enumConstructor(expected);
			throw new Error(ECustom('Expected $expected but got ${Std.string(token)} at line $line'));
		}
	}

	// ---

	/**
	 * Parses a list of tokens or a string into a `Ini` class.
	 * @param tokens Either `String` or `Array<Token>`
	 * @return Returned a fully structured `Ini` class.
	 */
	public static function parse(tokens:EitherType<String, Array<Token>>, ?flags:ConfigFlags):Ini {
		final tokens:Array<Token> = tokens is String ? Lexer.tokenize(tokens, flags) : cast tokens;
		return new Parser(tokens).parseIni();
	}
}
