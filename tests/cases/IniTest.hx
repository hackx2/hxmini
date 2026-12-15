package cases;

import mini.Ini;
import mini.Lexer.LexerFlags;
import utest.Assert;
import utest.Test;

using StringTools;

class IniTest extends Test {
	@:ignore
	static function eval(str:String, ?flags:LexerFlags) {
		return mini.Ini.parse(str, flags);
	}

	function testRoot() {
		Assert.equals("haaiiii", eval('meow=haaiiii').get('meow'));
		Assert.equals("haaiiii", eval('meow="haaiiii"').get('meow'));
	}

	function testSections() {
		Assert.equals("haaiiii", eval('[meow]\nmeow=haaiiii').section('meow').get('meow'));
		Assert.equals("haaiiii", eval('[meow] meow=haaiiii', LexerFlags.DEFAULT & ~LexerFlags.STRICT).section('meow').get('meow'));
		Assert.raises(() -> eval('[meow] meow=haaiiii'));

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
        ini.set('yes', 'yuh uh');
        Assert.isTrue(ini.getBoolean('yes'));
        
        ini.set('no', 'nuh uh');
        Assert.isFalse(ini.getBoolean('no'));
    }
}
