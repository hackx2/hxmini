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
    }
    // AAA IM SO LAZYYYYY
    function testComments() {
        final ini = new Ini();
        final comment = ini.comment('hewwo!');
        Assert.isTrue(Ini.stringify(ini).contains('hewwo!'));
        ini.remove(comment);
        Assert.isFalse(Ini.stringify(ini).contains('hewwo!'));
    }
}