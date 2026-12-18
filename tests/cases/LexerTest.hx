package cases;

import mini.utils.ConfigFlags;
import utest.Assert;
import mini.Lexer;
import utest.Test;

class LexerTest extends Test {
	function testHeaderComment() {
		final sure = "
        [hi] # sure
        yo=y
        ";
		final e = Lexer.tokenize(sure).map(t -> t.token);
		final tokens:Array<TokenType> = [
			Newline,
			SectionStart,
			SectionName("hi"),
			SectionEnd,
			Comment(" sure", HASHTAG, true),
			Newline,
			Key("yo"),
			Delimiter(EQUALS),
			Value("y", false),
			Newline
		];
		Assert.same(tokens,e);
	}

	function testIntegrity() {
		final flags = ConfigFlags.DEFAULT | COLON_DELIMITERS;
		final tokens = Lexer.tokenize("a=b\nc:d # meow\n e=\n", flags).map(t -> t.token);
		Assert.same([
			Key("a"), Delimiter(EQUALS), Value("b",false), Newline,
			Key("c"), Delimiter(COLON), Value("d",false), Comment(" meow", HASHTAG, true), Newline,
			Key("e"), Delimiter(EQUALS), Value("",false), Newline
		], tokens);
	}
}
