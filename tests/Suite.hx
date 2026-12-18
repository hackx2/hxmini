package tests;

import utest.Runner;
import utest.ui.Report;
import cases.*;

class Suite {
	static function main() {
		final r = new Runner();
        r.addCase(new LexerTest());
		r.addCase(new IniTest());
		r.addCase(new ParserText());
		Report.create(r);
		r.run();
	}
}
