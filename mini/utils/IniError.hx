package mini.utils;

import haxe.extern.EitherType;

class IniError {
    public var msg:String;
    public var line:Int; // unused atm...
    // trying to think of an actual way to use this class -orbl

    public function new(msg:EitherType<String, ErrorKind>, ?line:Int) {
        if(msg is String) this.msg = msg;
        this.line = line;
        // ? add columns too?
    }

    public function toString():String {
        return msg;
    }
}

enum ErrorKind {
    ENotTooSure;
}