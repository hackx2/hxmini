package mini;

import mini.Lexer.CommentVariant;
import mini.Lexer.LexerFlags;
import haxe.extern.EitherType;
import mini.Lexer.Token;
import mini.utils.Error;
import mini.Ini;

using StringTools;

enum Entry {
	Pair(key:String, val:String);
	Comment(text:String, variant:CommentVariant, ?isInline:Bool);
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
                case Identifier(_): 
                    current.entries.push(parseKeyValue());
                    switch peek() {
                        case Comment(text, variant):
                            next();
                            current.entries.push(Comment(text, variant, true));
                        default: 
                    }
                case Comment(c, variant):
                    next();
                    current.entries.push(Comment(c, variant));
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
            case SectionName(name) | Identifier(name): name;
            default: throw new Error(ECustom('Expected section name at line $line'));
        }

        expect(SectionEnd);
        return new Section(name);
    }

    function parseKeyValue():Entry {
        final key = switch next() {
            case Identifier(s): s;
            default: throw new Error(ECustom('Expected key at line $line'));
        }

        expect(Equals);

        final value = switch next() {
            case StringLit(s) | Identifier(s): s;
            default: throw new Error(ECustom('Expected value after key $key at line $line'));
        }

        return Pair(key, value);
    }

	// ---

	inline function peek(?offset:Int = 0):Token { // -w-
        offset ??= 0;
        final position:Int = pos - offset;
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
		if (!Type.enumEq(token, expected)) { // mrrp~
			throw new Error(ECustom('Expected ${Std.string(expected)} but got ${Std.string(token)} at line $line'));
		}
	}

	// ---

	/**
	 * Parses a list of tokens or a string into a `Ini` class.
	 * @param tokens Either `String` or `Array<Token>`
	 * @return Returned a fully structured `Ini` class.
	 */
    public static function parse(tokens:EitherType<String, Array<Token>>, ?flags:LexerFlags):Ini {
		final tokens:Array<Token> = tokens is String ? Lexer.tokenize(tokens, flags) : cast tokens;
        return new Parser(tokens).parseIni();
    }
}
