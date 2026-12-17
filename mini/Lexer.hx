package mini;

import mini.utils.Error;

using StringTools;

// TODO: move validation to the parser ^w^
@:nullSafety(Strict)
class Lexer {
	/** config **/
	public var flags:LexerFlags;
	var __data:String;

	public function new(__data:String, flags:LexerFlags = NONE) {
		this.__data = __data;
		this.flags = flags;
		pos = _stripBOM();
	}

	// https://en.wikipedia.org/wiki/Byte_order_mark
	@:noCompletion function _stripBOM() {
		if(peek(0) == 0xFEFF) return 1;
		if(peek(0) == 0xEF && peek(1) == 0xBB && peek(2) == 0xBF) return 3;
		return 0;
	}

	var tokens:Array<Token> = [];
	var pos:Int = 0;
	var line:Int = 1;
	var pointer:Int = 0;

	public function nextToken():Token {
		while (pointer >= tokens.length) {
			if (tokens.length > 0) {
				tokens.resize(0);
				pointer = 0;
			}

			if (pos >= __data.length) return Eof;
			doLine();
		}
		return tokens[pointer++];
	}

	function doLine() {
		skipSpaces();

		if (isEol()) {
			consumeEol();
			return;
		}

		final c:Int = peek();

		if (isCommentPrefix(c)) {
			tokens.push(readComment());
			consumeEol();
			return;
		}

		if (c == '['.code && doSectionHeader()) {
			return;
		}

		doKeyValue();
	}

	function readComment(isInline:Bool = false) {
		final variant = next() == '#'.code ? HASHTAG : SEMICOLON;
		return Comment(advanceToEol().rtrim(), variant, isInline);
	}

	function doSectionHeader():Bool {
		final start:Int = pos;
		final close:Int = __data.indexOf("]", start + 1);

		final isStrict = flags.contains(STRICT);

		if (close == -1 || close >= findEol(start)) {
			if (isStrict) throw new Error(ECustom('Unclosed section header at line $line'));
			return false;
		}

		final name:String = __data.substring(start + 1, close).trim();
		if (name.length == 0) {
			if (isStrict) throw new Error(ECustom('Empty section name at line $line'));
			return false;
		}

		pos = close + 1;
		tokens.push(SectionStart);
		tokens.push(SectionName(name));
		tokens.push(SectionEnd);

		skipSpaces();
		if (!isEol()) {
			if (isInlineComment()) {
				tokens.push(readComment(true));
			} else if (isStrict) {
				throw new Error(ECustom('Unexpected text after section header at line $line'));
			} else {
				tokens.push(Newline);
				doKeyValue();
				return true;
			}
		}
		consumeEol();
		return true;
	}

	function findDelimiter(from, eol:Int):Int {
		final allowColon = flags.contains(COLON_DELIMITERS);
		for(i in from...eol) {
			final code = __data.fastCodeAt(i);
			if(code == "=".code || (allowColon && code == ":".code)) return i;
		}
		return -1;
	}

	function doKeyValue():Void {
		final start:Int = pos;
		final eol = findEol(start);

		final eq = findDelimiter(start, eol);

		final isStrict = flags.contains(STRICT);

		if (eq == -1 || eq >= eol) {
			final expected = flags.contains(COLON_DELIMITERS) ? "'=' or ':'" : "'='";
			if (isStrict) throw new Error(ECustom('Expected $expected at line $line'));
			advanceToEol();
			consumeEol();
			return;
		}

		final delimiterType:DelimiterType = __data.charAt(eq);

		final key:String = __data.substring(start, eq).rtrim();
		if (key.length == 0) {
			if (isStrict) throw new Error(ECustom('Missing key at line $line'));
			advanceToEol();
			consumeEol();
			return;
		}

		tokens.push(Key(key));
		tokens.push(Delimiter(delimiterType));

		pos = eq + 1;
		doValue();
		consumeEol();
	}

	function doValue():Void {
		skipSpaces();

		final valueStart:Int = pos;
		final valueLine:Int = line;
		final c:Int = peek();

		final isStrict = flags.contains(STRICT);

		if (c == '"'.code || c == "'".code) {
			next();
			final s:Null<String> = readString(c);

			if (s != null) {
				skipSpaces();
				if (isEol()) {
					tokens.push(Value(s));
					return;
				}
				if (isInlineComment()) {
					tokens.push(Value(s));
					tokens.push(readComment(true));
					return;
				}
				if (isStrict) throw new Error(ECustom('Unexpected text after quoted value at line $line'));
			} else if (isStrict) {
				throw new Error(ECustom('unclosed string starting at line $valueLine'));
			}

			pos = valueStart;
			line = valueLine;
		}

		final raw:String = advanceToEol();

		if (flags.contains(INLINE_COMMENTS)) {
			final split:Int = findInlineComment(raw);
			if (split != -1) {
				tokens.push(Key(raw.substring(0, split).rtrim()));
				// back to the comment prefix
				pos = valueStart+split;
				tokens.push(readComment(true));
				return;
			}
		}

		tokens.push(Key(raw.trim()));
	}

	/** index of comment prefix within the given str **/
	function findInlineComment(s:String):Int {
		for (i in 1...s.length) {
			final ch:Int = s.fastCodeAt(i);
			if (isCommentPrefix(ch)) {
				final prev:Int = s.fastCodeAt(i - 1);
				if (prev == " ".code || prev == "\t".code) return i;
			}
		}
		return -1;
	}

	function readString(quote:Int):Null<String> {
		final buf:StringBuf = new StringBuf();

		final isMultiline:Bool = flags.contains(MULTILINE_STRINGS) && peek() == quote && peek(1) == quote;
		final isRawString:Bool = flags.contains(RAW_VALUES) || quote == "'".code;

		// multiline... skip the next 2 quotes
		if (isMultiline) pos += 2;

		while (true) {
			if (pos >= __data.length)
				return null;

			final code:Int = next();

			if (isMultiline && code == quote && peek() == quote && peek(1) == quote) {
				pos += 2;
				break;
			}

			if (!isMultiline && code == quote) break;

			if (!isRawString && code == "\\".code && pos < __data.length) {
				final nextCode:Int = next();
				switch nextCode {
					case '"'.code | "'".code | "\\".code: buf.addChar(nextCode);
					case 'n'.code: buf.addChar("\n".code);
					case 'r'.code: buf.addChar("\r".code);
					case 't'.code: buf.addChar("\t".code);
					default:
						buf.addChar("\\".code);
						buf.addChar(nextCode);
						if (nextCode == "\n".code) line++;
				}
				continue;
			}

			if (code == "\n".code) line++;

			buf.addChar(code);
		}

		return buf.toString();
	}

	inline function next():Int return pos < __data.length ? __data.fastCodeAt(pos++) : -1;
	inline function peek(?offset:Int = 0):Int {
		final pos = pos + (offset??0);
		return pos < __data.length ? __data.fastCodeAt(pos) : -1;
	}
	
	inline function isInlineComment() return flags.contains(INLINE_COMMENTS) && isCommentPrefix(peek());
	inline function isSpace(c:Int):Bool return c == " ".code || c == "\t".code;
	inline function isCommentPrefix(c:Int):Bool return (flags.contains(SEMICOLON_COMMENTS) && c == ';'.code) || (flags.contains(HASHTAG_COMMENTS) && c == "#".code);
	inline function skipSpaces() while (isSpace(peek())) pos++;
	inline function isEol():Bool {
		final c = peek();
		return c == -1 || c == "\n".code || (c == "\r".code && peek(1) == "\n".code);
	}

	function findEol(from:Int):Int {
		var i:Int = from;
		while (i < __data.length && __data.fastCodeAt(i) != "\n".code) i++;
		return i;
	}

	function advanceToEol():String {
		final start:Int = pos;
		while (!isEol()) pos++;
		return __data.substring(start, pos);
	}

	function consumeEol():Void {
		if (peek() == "\r".code && peek(1) == "\n".code) pos++;
		if (peek() == "\n".code) {
			pos++;
			line++;
			tokens.push(Newline);
		}
	}

	//////////////////////////////////////////////////////////////////////////////////////

	/** tokenize it!!!! **/
	public static function tokenize(__data:String, ?flags:Null<LexerFlags>):Array<Token> {
		final lexer:Lexer = new Lexer(__data, flags ?? LexerFlags.DEFAULT);
		final tokens:Array<Token> = new Array<Token>();

		var token;
		while ((token = lexer.nextToken()) != Eof) {
			tokens.push(token);
		}

		return tokens;
	}
}

// ? Should we rename this to CommentPrefix?
// ? Should we move both this, and DelimiterType to another file?
enum abstract CommentVariant(String) to String from String {
	final SEMICOLON:CommentVariant = ';';
	final HASHTAG:CommentVariant = '#';
}

enum abstract DelimiterType(String) to String from String {
	final EQUALS = "=";
	final COLON = ":";
}

enum Token {
	SectionStart; // [
	SectionName(name:String); // [ ... ]
	SectionEnd; // ]

	Key(s:String); // ... =
	Delimiter(type:DelimiterType); // =
	Value(s:String); // = ...

	Newline; // \n
	Comment(comment:String, variant:CommentVariant, isInline:Bool);
	Eof;
}

enum abstract LexerFlags(Int) to Int from Int { // i love numbers <3
	var NONE = 0x00;

	/** complains about everything ^w^ **/
	var STRICT = 1 << 0;
	/**
	 * Allow multiline strings.
	 *
	 * e.g.:
	 * ```ini
	 * val = """
	 * string here!!
	 * """
	 * ```
	 */
	var MULTILINE_STRINGS = 1 << 1;
	var INLINE_COMMENTS = 1 << 2;
	var SEMICOLON_COMMENTS = 1 << 3;
	var HASHTAG_COMMENTS = 1 << 4;

	/**
	 * Also allow colon delimiters (like Python)
	 *
	 * e.g.:
	 * ```ini
	 * val: "waves"
	 * ```
	 */
	var COLON_DELIMITERS = 1 << 5;

	/**
	 * Stores values as written (doesn't escape anything).  ((( !!!CURRENTLY ISN'T FUNCTIONAL... PLEASE REFRAIN FROM USING!!! )))
	 *
	 * e.g.:
	 * ```ini
	 * val = "C:\new\tab\or\something"
	 * ```
	 */
	var RAW_VALUES = 1 << 6;


	//todo: more flags n' stuff... give ppl more control over this ^w^

	public static final DEFAULT:LexerFlags = STRICT | MULTILINE_STRINGS | SEMICOLON_COMMENTS | HASHTAG_COMMENTS | INLINE_COMMENTS; // make a macro do all dis

	public inline function contains(val:LexerFlags) {
		return (this & val) == val;
	}
}