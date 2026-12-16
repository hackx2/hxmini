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
		final e = Lexer.tokenize(sure);
		final tokens:Array<Token> = [
			Newline,
			SectionStart,
			SectionName("hi"),
			SectionEnd,
			Comment(" sure", HASHTAG, true),
			Newline,
			Identifier("yo"),
			Delimiter(EQUALS),
			Identifier("y"),
			Newline
		];
		Assert.same(tokens,e);
	}
}
