package cases;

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
			Key("y"),
			Newline
		];
		Assert.same(tokens,e);
	}
}
