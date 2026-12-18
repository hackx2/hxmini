package mini;

import mini.Lexer.TokenType;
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
	
	public var line(get, never):Int;
	@:noCompletion inline function get_line():Int {
		return (pos > 0 && pos <= tokens.length) ? tokens[pos - 1].line : 1;
	}

	public var flags:ConfigFlags;

	public function new(tokens:Array<Token>, ?flags:ConfigFlags) {
		this.flags = flags ?? ConfigFlags.DEFAULT;
		this.tokens = tokens;
	}

	@:access(mini.Ini)
	public function parseIni():Ini {
		final doc = new Ini();
		var current:Section = doc;

		while (peek().token != Eof) {
			switch peek().token {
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
				default: throw new Error(ECustom("Unexpected token at line " + peek().line + ": " + Std.string(peek().token)));
			}
		}

		return doc;
	}

	function parseSection():Section {
		expect(SectionStart);

		final name = switch next().token {
			case SectionName(name) | Key(name): name;
			default: throw new Error(ECustom('Expected section name at line $line'));
		}

		expect(SectionEnd);
		return new Section(name);
	}

	function parseKeyValue():Entry {
		final key = switch next().token {
			case Key(s): s;
			default: throw new Error(ECustom('Expected key at line $line'));
		}

		// `EQUALS` is just a placeholder... `expects` compares index rather than comparing directly
		expect(Delimiter(EQUALS));

		final delimiter:DelimiterType = switch peek(-1).token {
			case Delimiter(type): type;
			default: throw new Error(ECustom('unreachable'));
		}

		final value = switch next().token {
			case Value(s) | Key(s): s;
			default: throw new Error(ECustom('Expected value after key $key at line $line'));
		}

		return Pair(key, value, delimiter);
	}

	// ---

	inline function peek(?offset:Int = 0):Token { // -w-
		offset ??= 0;
		final position:Int = pos + offset;
		if(position >= 0 && position < tokens.length) return tokens[position];
		return new Token(Eof, tokens.length > 0 ? tokens[tokens.length - 1].line : 1);
	}

	inline function next():Token {
		if (pos >= tokens.length) throw new Error(ECustom("Unexpected end of input at line " + line));
		return tokens[pos++];
	}

	inline function expect(expected:TokenType):Void {
		final token:Token = next();
		if (Type.enumIndex(token.token) != Type.enumIndex(expected)) { // mrrp~
			final expected = Type.enumConstructor(expected);
			throw new Error(ECustom('Expected $expected but got ${token.token} at line $line'));
		}
	}

	// ---

	public static function parse(tokens:EitherType<String, Array<Token>>, ?flags:ConfigFlags):Ini {
		final tokens:Array<Token> = tokens is String ? Lexer.tokenize(tokens, flags) : cast tokens;
		return new Parser(tokens, flags).parseIni();
	}
}
