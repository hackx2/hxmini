package mini.utils;

enum abstract ConfigFlags(Int) to Int from Int { // i love numbers <3
	var NONE = 0x00;

	/** complains about everything ^w^ **/
	var STRICT = 1 << 0;
    
	/**
	 * Allow multiline strings.
	 *
	 * e.g.:
	 * ```ini
	 * val = """
	 * string here!!
	 * """
	 * ```
	 */
	var MULTILINE_STRINGS = 1 << 1;
	var INLINE_COMMENTS = 1 << 2;
	var SEMICOLON_COMMENTS = 1 << 3;
	var HASHTAG_COMMENTS = 1 << 4;

	/**
	 * Also allow colon delimiters (like Python)
	 *
	 * e.g.:
	 * ```ini
	 * val: "waves"
	 * ```
	 */
	var COLON_DELIMITERS = 1 << 5;

	/**
	 * Stores values as written (doesn't escape anything).  ((( !!!CURRENTLY ISN'T FUNCTIONAL... PLEASE REFRAIN FROM USING!!! )))
	 *
	 * e.g.:
	 * ```ini
	 * val = "C:\new\tab\or\something"
	 * ```
	 */
	var RAW_VALUES = 1 << 6;


	//todo: more flags n' stuff... give ppl more control over this ^w^

	public static final DEFAULT:ConfigFlags = STRICT | MULTILINE_STRINGS | SEMICOLON_COMMENTS | HASHTAG_COMMENTS | INLINE_COMMENTS; // make a macro do all dis

	public inline function contains(val:ConfigFlags) {
		return (this & val) == val;
	}
}