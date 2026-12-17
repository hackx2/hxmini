package mini.utils;

import haxe.extern.EitherType;

class IniError {
    public var msg:String;
    public var line:Int;

    public function new(msg:EitherType<String, ErrorKind>, line:Int) {
        this.msg = msg;
        this.line = line;
        // ? add columns too?
    }

    public function toString():String {
        return 'todo';
    }
}

enum ErrorKind {
    ENotTooSure;
}