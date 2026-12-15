// =====================================================================
// Modified by the hanlokesu/PB64Basic fork (https://github.com/hanlokesu/PB64Basic).
// Derived from benstopics/powerbasilisk (https://github.com/benstopics/powerbasilisk), Apache-2.0.
// See LICENSE for the full license terms.
// =====================================================================
#[derive(Debug, Clone, PartialEq)]
pub enum Token {
    // Literals
    IntegerLiteral(i64),
    /// Floating-point literal: the rounded f64 value, the original source
    /// number text (no type suffix), and the PB precision class
    /// (0=SINGLE, 1=DOUBLE, 2=EXT) chosen from the suffix or mantissa width.
    /// The source text preserves the literal's fixed/scientific form, which
    /// WRITE# needs (e.g. "100000000" vs "1E+8").
    FloatLiteral(f64, String, u8),
    StringLiteral(String),
    /// `"..."$$` — a WIDE (UTF-16) string literal (CHW WSTRING_Data_Type).
    /// The lexer consumes the trailing `$$` so the parser can build a
    /// UTF-16 BSTR instead of an ANSI one (batch280).
    WideStringLiteral(String),

    // Identifiers and constants
    Identifier(String),      // e.g. "Cash", "CoName$", "i&"
    PercentConstant(String), // e.g. "%IDYES", "%TRUE"

    // Keywords
    And,
    As,
    Byref,
    Byval,
    Call,
    Case,
    Close,
    Cur, // CUR type
    Decr,
    Dim,
    Do,
    Double,
    Dword,
    Empty,
    Else,
    ElseIf,
    End,
    Exit,
    Ext,
    For,
    Function,
    FastProc,
    Global,
    GoSub,
    GoTo,
    If,
    Incr,
    Integer,
    Is,
    Iterate,
    Lbound,
    Local,
    Long,
    Loop,
    Mod,
    Next,
    Not,
    On,
    Open,
    Optional,
    Or,
    Output,
    Append,
    Input, // the keyword INPUT (for OPEN FOR INPUT)
    Print,
    Quad,
    Redim,
    Register,
    Resume,
    Return,
    Select,
    Single,
    Static,
    Step,
    String_,
    Sub,
    Then,
    Threaded,
    To,
    Type,
    Union,
    Enum,
    Ubound,
    Until,
    Wend,
    While,
    Xor,
    Eqv,
    Imp,

    // Preprocessor directives (kept as tokens after preprocessing)
    // These are mostly consumed by the preprocessor, but INCLUDE may appear
    HashInclude,
    HashCompile,
    HashDim,
    HashIf,
    HashElseIf,
    HashElse,
    HashEndIf,
    HashRegister,
    HashDebug,
    HashLink,

    // Operators
    Plus,
    Minus,
    Star,
    Slash,
    Backslash, // integer division
    Caret,     // exponent
    Eq,        // =
    Neq,       // <>
    Lt,
    Gt,
    Lte,       // <=
    Gte,       // >=
    Ampersand, // & (string concat)

    // Delimiters
    LParen,
    RParen,
    Comma,
    Semicolon,
    Colon, // : (label marker / statement separator)
    Hash,  // # (file number prefix)
    Dot,
    /// `@expr` — pointer dereference prefix operator (CHW PTR / @ operator).
    /// `@ptr.member` reads a member through a PTR variable (official WinAPI
    /// inline helpers use this, e.g. WinNT.inc TP_* subs).  batch306.
    At,
    DotDot,   // .. (range in SELECT CASE)
    LBracket, // [ (inline-ASM indirect addressing)
    RBracket, // ]
    Question, // ? — MSGBOX statement abbreviation (PB official, CHW msgbox_s.htm)

    // Raw text of an inline-ASM line captured by the lexer (! prefix)
    AsmText(String),

    // Special
    Underscore, // line continuation (shouldn't appear in final tokens)
    Eol,        // end of logical line
    Eof,

    // Declare keyword
    Declare,

    // ObjExtern keyword (FORK EXTENSION; external data symbol from a linked obj)
    ObjExtern,

    // DLL export/import keywords
    Export,
    Common,
    Alias,
    Lib,
    Callback,

    // Additional keywords for completeness
    Error,
    Macro,
    EndMacro,
    Replace, // REPLACE statement
    Remove,  // REMOVE$ or REMOVE
    Shared,
    ReDimPreserve, // legacy marker kept for compatibility; PRESERVE is a real token now
    Preserve,      // REDIM PRESERVE (CHW REDIM_statement.htm)

    // FREEFILE
    FreeFile,
}

impl Token {
    /// Try to match a keyword (case-insensitive). Returns None if not a keyword.
    pub fn from_keyword(word: &str) -> Option<Token> {
        match word.to_uppercase().as_str() {
            "ALIAS" => Some(Token::Alias),
            "AND" => Some(Token::And),
            "AS" => Some(Token::As),
            "BYREF" => Some(Token::Byref),
            "BYVAL" => Some(Token::Byval),
            "CALL" => Some(Token::Call),
            "CASE" => Some(Token::Case),
            "CLOSE" => Some(Token::Close),
            "CUR" => Some(Token::Cur),
            "DECR" => Some(Token::Decr),
            "DIM" => Some(Token::Dim),
            "CALLBACK" => Some(Token::Callback),
            "DECLARE" => Some(Token::Declare),
            "DO" => Some(Token::Do),
            "DOUBLE" => Some(Token::Double),
            "DWORD" => Some(Token::Dword),
            "EMPTY" => Some(Token::Empty),
            "ELSE" => Some(Token::Else),
            "ELSEIF" => Some(Token::ElseIf),
            "END" => Some(Token::End),
            "ERROR" => Some(Token::Error),
            "EXIT" => Some(Token::Exit),
            "EXPORT" => Some(Token::Export),
            "COMMON" => Some(Token::Common),
            "EXT" => Some(Token::Ext),
            "FOR" => Some(Token::For),
            "FREEFILE" => Some(Token::FreeFile),
            "FUNCTION" => Some(Token::Function),
            "FASTPROC" => Some(Token::FastProc),
            "GLOBAL" => Some(Token::Global),
            "GOSUB" => Some(Token::GoSub),
            "GOTO" => Some(Token::GoTo),
            "IF" => Some(Token::If),
            "INCR" => Some(Token::Incr),
            "INPUT" => Some(Token::Input),
            "INTEGER" => Some(Token::Integer),
            "IS" => Some(Token::Is),
            "ITERATE" => Some(Token::Iterate),
            "LBOUND" => Some(Token::Lbound),
            "LIB" => Some(Token::Lib),
            "LOCAL" => Some(Token::Local),
            "LONG" => Some(Token::Long),
            "LOOP" => Some(Token::Loop),
            "MACRO" => Some(Token::Macro),
            "MOD" => Some(Token::Mod),
            "NEXT" => Some(Token::Next),
            "NOT" => Some(Token::Not),
            "OBJEXTERN" => Some(Token::ObjExtern),
            "ON" => Some(Token::On),
            "OPEN" => Some(Token::Open),
            "OPTIONAL" => Some(Token::Optional),
            "OPT" => Some(Token::Optional),
            "OR" => Some(Token::Or),
            "OUTPUT" => Some(Token::Output),
            "APPEND" => Some(Token::Append),
            "PRINT" => Some(Token::Print),
            "QUAD" => Some(Token::Quad),
            "REDIM" => Some(Token::Redim),
            "PRESERVE" => Some(Token::Preserve),
            "REGISTER" => Some(Token::Register),
            "REMOVE" => Some(Token::Remove),
            "REPLACE" => Some(Token::Replace),
            "RESUME" => Some(Token::Resume),
            "RETURN" => Some(Token::Return),
            "SELECT" => Some(Token::Select),
            "SHARED" => Some(Token::Shared),
            "SINGLE" => Some(Token::Single),
            "STATIC" => Some(Token::Static),
            "STEP" => Some(Token::Step),
            "STRING" => Some(Token::String_),
            "SUB" => Some(Token::Sub),
            "THEN" => Some(Token::Then),
            "THREADED" => Some(Token::Threaded),
            "TO" => Some(Token::To),
            "TYPE" => Some(Token::Type),
            "UNION" => Some(Token::Union),
            "ENUM" => Some(Token::Enum),
            "UBOUND" => Some(Token::Ubound),
            "UNTIL" => Some(Token::Until),
            "WEND" => Some(Token::Wend),
            "WHILE" => Some(Token::While),
            "XOR" => Some(Token::Xor),
            "EQV" => Some(Token::Eqv),
            "IMP" => Some(Token::Imp),
            _ => None,
        }
    }

    /// Canonical (upper-case) source spelling of a keyword token.
    ///
    /// The lexer folds the source word into the token, so the spelling is gone
    /// by the time the parser runs.  Several PowerBASIC positions accept a
    /// reserved word as a *name* -- `METHOD Remove`, `METHOD Sub`, a TYPE field
    /// named `Next` -- and there the parser has to hand the name back to the
    /// symbol table.  Keeping the table next to `from_keyword` means a new
    /// keyword is spelled in exactly one place.
    pub fn keyword_spelling(&self) -> Option<&'static str> {
        Some(match self {
            Token::Alias => "ALIAS",
            Token::And => "AND",
            Token::As => "AS",
            Token::Byref => "BYREF",
            Token::Byval => "BYVAL",
            Token::Call => "CALL",
            Token::Callback => "CALLBACK",
            Token::Case => "CASE",
            Token::Close => "CLOSE",
            Token::Common => "COMMON",
            Token::Cur => "CUR",
            Token::Declare => "DECLARE",
            Token::Decr => "DECR",
            Token::Dim => "DIM",
            Token::Do => "DO",
            Token::Double => "DOUBLE",
            Token::Dword => "DWORD",
            Token::Else => "ELSE",
            Token::ElseIf => "ELSEIF",
            Token::Empty => "EMPTY",
            Token::End => "END",
            Token::EndMacro => "END MACRO",
            Token::Enum => "ENUM",
            Token::Eqv => "EQV",
            Token::Error => "ERROR",
            Token::Exit => "EXIT",
            Token::Export => "EXPORT",
            Token::Ext => "EXT",
            Token::FastProc => "FASTPROC",
            Token::For => "FOR",
            Token::FreeFile => "FREEFILE",
            Token::Function => "FUNCTION",
            Token::Global => "GLOBAL",
            Token::GoSub => "GOSUB",
            Token::GoTo => "GOTO",
            Token::If => "IF",
            Token::Imp => "IMP",
            Token::Incr => "INCR",
            Token::Input => "INPUT",
            Token::Integer => "INTEGER",
            Token::Is => "IS",
            Token::Iterate => "ITERATE",
            Token::Lbound => "LBOUND",
            Token::Lib => "LIB",
            Token::Local => "LOCAL",
            Token::Long => "LONG",
            Token::Loop => "LOOP",
            Token::Macro => "MACRO",
            Token::Mod => "MOD",
            Token::Next => "NEXT",
            Token::Not => "NOT",
            Token::ObjExtern => "OBJEXTERN",
            Token::On => "ON",
            Token::Open => "OPEN",
            Token::Optional => "OPTIONAL",
            Token::Or => "OR",
            Token::Output => "OUTPUT",
            Token::Append => "APPEND",
            Token::Preserve => "PRESERVE",
            Token::Print => "PRINT",
            Token::Quad => "QUAD",
            Token::Redim => "REDIM",
            Token::ReDimPreserve => "REDIM PRESERVE",
            Token::Register => "REGISTER",
            Token::Remove => "REMOVE",
            Token::Replace => "REPLACE",
            Token::Resume => "RESUME",
            Token::Return => "RETURN",
            Token::Select => "SELECT",
            Token::Shared => "SHARED",
            Token::Single => "SINGLE",
            Token::Static => "STATIC",
            Token::Step => "STEP",
            Token::String_ => "STRING",
            Token::Sub => "SUB",
            Token::Then => "THEN",
            Token::Threaded => "THREADED",
            Token::To => "TO",
            Token::Type => "TYPE",
            Token::Ubound => "UBOUND",
            Token::Union => "UNION",
            Token::Until => "UNTIL",
            Token::Wend => "WEND",
            Token::While => "WHILE",
            Token::Xor => "XOR",
            _ => return None,
        })
    }

    pub fn is_type_keyword(&self) -> bool {
        matches!(
            self,
            Token::Long
                | Token::Integer
                | Token::Double
                | Token::Single
                | Token::String_
                | Token::Quad
                | Token::Dword
                | Token::Ext
                | Token::Cur
        )
    }
}

/// A token with source location info
#[derive(Debug, Clone)]
pub struct Located {
    pub token: Token,
    pub line: usize,
    pub col: usize,
    pub file: Option<String>,
    /// Original source spelling of an identifier (without any type suffix).
    /// `Token::Identifier` is upper-cased for case-insensitive matching, but
    /// external symbol names (DECLARE ... LIB / #LINK objects) are matched
    /// case-sensitively by the COFF linker and GetProcAddress, so the parser
    /// keeps the spelling the programmer wrote.
    pub raw: Option<String>,
}
