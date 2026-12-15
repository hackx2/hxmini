package cases;

import mini.Lexer.LexerFlags;
import utest.Assert;
import utest.Test;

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
    function name() {
        
    }
}