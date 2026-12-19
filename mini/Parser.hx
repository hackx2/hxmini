package mini;

import mini.Lexer.TokenType;
import mini.Lexer.DelimiterType;
import mini.Lexer.CommentVariant;
import mini.utils.ConfigFlags;
import haxe.extern.EitherType;
import mini.Lexer.Token;
import mini.utils.IniError;
import mini.Ini;

using StringTools;

enum Entry {
	// key-value pair (e.g. key(=/:)value)
	Pair(key:String, val:String, ?delimiter:DelimiterType);
	// (;/#) comment!!!
	Comment(text:String, variant:CommentVariant, isInline:Bool);
	Newline;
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
					final entry = parseKeyValue();
					if(entry != null) current.entries.push(entry);
				case Delimiter(_):
					if(flags.contains(STRICT)) {
						throw new IniError('missing key at line ${peek().line}');
					}
					skipLine();
				case Comment(text, variant, isInline):
					next();
					current.entries.push(Comment(text, variant, isInline));
				case Newline:
					final token = tokens[pos - 1].token;
					if (pos == 0 || Type.enumEq(token, Newline)) {
						current.entries.push(Newline);
					}
					next();
				case Eof: break;
				default: throw new IniError("Unexpected token at line " + peek().line + ": " + Std.string(peek().token));
			}
		}

		return doc;
	}

	function parseSection():Section {
		expect(SectionStart);

		final name = switch next().token {
			case SectionName(name): name;
			default: throw new IniError('Expected section name at line $line');
		}

		//expect(SectionEnd);
		switch peek().token {
			case SectionEnd: next();
			default: if(flags.contains(STRICT)) throw new IniError('Unclosed section header at line $line');
		}

		// non strict mode allows you to define pairs (key=val)
		// on the same line as the header.
		if(flags.contains(STRICT)) switch peek().token {
			case Newline | Eof | Comment(_, _, true):
			default:
				// pairs & non-inline comments shouldn't be defined on the same line as header (inline comments are fine)
				throw new IniError('Unexpected content after section header at line ${peek().line}');
		}

		return new Section(name);
	}

	function parseKeyValue():Null<Entry> {
		final key = switch next().token {
			case Key(s): s;
			default: throw new IniError('Expected key at line $line');
		}

		final delimiter:Null<DelimiterType> = switch peek().token {
			case Delimiter(type):
				next();
				type;
			default: 
				if(flags.contains(STRICT)) {
					// ? allow custom delimiters?
					final expected = flags.contains(COLON_DELIMITERS) ? "'=' or ':'" : "'='";
					throw new IniError('Expected $expected at line $line');
				}
				skipLine();
				return null;
		}

		final value = switch next().token {
			case Value(s, quoted):
				//quoted ??= false;
				if(!quoted && flags.contains(STRICT) && startsWithQuote(s)) {
					throw new IniError('Malformed quoted val at line $line');
				}
				s;
			default: throw new IniError('Expected value after key $key at line $line');
		}

		return Pair(key, value, delimiter ?? EQUALS);
	}
	
	// as the name suggests, this method checks on whether `s` starts with a `"` or `'`.
	function startsWithQuote(s:String) {
		return s.length > 0 && (s.fastCodeAt(0) == '"'.code || s.fastCodeAt(0) == "'".code);
	}

	function skipLine():Void {
		while (true){
			switch peek().token {
				case Newline | Eof: return;
				default: next();
			}
		}
	}

	// ---

	inline function peek(?offset:Int = 0):Token { // -w-
		offset ??= 0;
		final position:Int = pos + offset;
		if(position >= 0 && position < tokens.length) return tokens[position];
		return new Token(Eof, tokens.length > 0 ? tokens[tokens.length - 1].line : 1);
	}

	inline function next():Token {
		if (pos >= tokens.length) throw new IniError("Unexpected end of input at line " + line);
		return tokens[pos++];
	}

	inline function expect(expected:TokenType):Void {
		final token:Token = next();
		if (Type.enumIndex(token.token) != Type.enumIndex(expected)) { // mrrp~
			final expected = Type.enumConstructor(expected);
			throw new IniError('Expected $expected but got ${token.token} at line $line');
		}
	}

	// ---

	public static function parse(tokens:EitherType<String, Array<Token>>, ?flags:ConfigFlags):Ini {
		final tokens:Array<Token> = tokens is String ? Lexer.tokenize(tokens, flags) : cast tokens;
		return new Parser(tokens, flags).parseIni();
	}
}
