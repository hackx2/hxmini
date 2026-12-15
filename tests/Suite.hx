package tests;

import utest.Runner;
import utest.ui.Report;
import cases.IniTest;

class Suite {
	static function main() {
		final r = new Runner();
		r.addCase(new IniTest());
		Report.create(r);
		r.run();
	}
}
