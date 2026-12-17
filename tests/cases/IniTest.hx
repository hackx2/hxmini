package cases;

import mini.Lexer;
import sys.io.File;
import mini.Ini;
import mini.utils.ConfigFlags;
import utest.Assert;
import utest.Test;

using StringTools;

class IniTest extends Test {
	function testRoot() {
		Assert.equals("haaiiii", Ini.parse('meow=haaiiii').get('meow'));
		Assert.equals("haaiiii", Ini.parse('meow="haaiiii"').get('meow'));
	}

	function testSections() {
		Assert.equals("haaiiii", Ini.parse('[meow]\nmeow=haaiiii').section('meow').get('meow'));
		Assert.equals("haaiiii", Ini.parse('[meow] meow=haaiiii', ConfigFlags.DEFAULT & ~ConfigFlags.STRICT).section('meow').get('meow'));
		//Assert.raises(() -> Ini.parse('[meow] meow=haaiiii'));

        //

        final ini = new Ini();
        ini.addSection('yes');
        Assert.equals('[yes]', ini.toString());
        ini.removeSection('yes');
        Assert.equals('', ini.toString());
	}

	// AAA IM SO LAZYYYYY
	function testComments() {
		final ini = new Ini();

		final comment = ini.comment('hewwo!');
		Assert.isTrue(Ini.stringify(ini).contains('hewwo!'));
		ini.removeEntry(comment);
		Assert.isFalse(Ini.stringify(ini).contains('hewwo!'));

        // Test inline comments on regular entries
		ini.set('hi', "meow");
		ini.comment(' yes', HASHTAG, true);
		Assert.equals('hi=meow # yes', ini.toString());
        final ini = new Ini();
        ini.addSection('meow').comment('mrrp', SEMICOLON, true);
        Assert.equals('[meow] ;mrrp', ini.toString());
	}

    function testTypedGets() {
        // GET BOOLEAN
        final ini = new Ini();
        ini.set('yes', 'yes');
        Assert.isTrue(ini.getBoolean('yes'));
        
        ini.set('no', '0');
        Assert.isFalse(ini.getBoolean('no'));

        // float
        ini.set('float', "1.23");
        Assert.floatEquals(1.23, ini.getFloat('float'));

        // int
        ini.set('int', "32");
        Assert.floatEquals(32, ini.getInt('int'));
    }

    function testGenericIni() {
        final ini = Ini.parse(File.getContent('tests/test.ini'));
        Assert.equals("orbl", ini.section("General").get('name'));
    }

    function testCodenameIni() {
        final ini = Ini.parse(File.getContent('tests/codename_mod.ini'), ConfigFlags.DEFAULT | COLON_DELIMITERS);

        final common = ini.section("Common");
        Assert.equals("Vs CORE", common.get('NAME'));
        Assert.equals("hackx2", common.get('AUTHOR'));
        Assert.equals("", common.get('DESCRIPTION'));
        Assert.equals("1.0.0 (polished ; cancelled build)", common.get('VERSION'));
        Assert.equals(3, common.getInt('API_VERSION'));
        Assert.equals('discord://-/invite/nDxJasK2dR', common.get('DOWNLOAD_LINK'));
        // i think this is enough for common?

        final flags = ini.section('Flags');
        Assert.isFalse(flags.getBoolean('DISABLE_WARNING_SCREEN'));
        Assert.isTrue(flags.getBoolean('DISABLE_LANGUAGES'));

        // redirect flag
        Assert.isTrue(ini.hasSection('StateRedirects.force'));

        // common.comment("mrrow");
        // File.saveContent('./meow.ini', ini.toString());
    }

    function testIntegrity() { // :DDDD
        final conf = ConfigFlags.DEFAULT | COLON_DELIMITERS;

        final ini = Ini.stringify(Ini.parse(File.getContent('tests/codename_mod.ini'), conf));
        final ini2 = Ini.stringify(Ini.parse(ini, conf));
        Assert.equals(ini, ini2);

        final ini3 = Ini.parse(ini2, conf);
        Assert.equals("Vs CORE", ini3.section('Common').get('NAME'));
        Assert.equals(3, ini3.section('Common').getInt('API_VERSION'));
    }
}
