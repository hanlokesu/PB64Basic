// =====================================================================
// Modified by the hanlokesu/PB64Basic fork (https://github.com/hanlokesu/PB64Basic).
// Derived from benstopics/powerbasilisk (https://github.com/benstopics/powerbasilisk), Apache-2.0.
// See LICENSE for the full license terms.
// =====================================================================
use crate::error::{PbError, PbResult};
use crate::token::{Located, Token};

/// Floating-point precision class for a numeric literal, matching the CHM
/// "Constants and Literals" rules.
#[derive(Clone, Copy, PartialEq, Debug)]
enum FloatPrec {
    Single,
    Double,
    Ext,
}

/// Number of written digit characters in the mantissa (before any e/E
/// exponent), counting leading and trailing zeros, excluding the decimal point.
fn mantissa_digit_count(num_str: &str) -> usize {
    let mantissa = match num_str.find(['e', 'E']) {
        Some(i) => &num_str[..i],
        None => num_str,
    };
    mantissa.chars().filter(|c| c.is_ascii_digit()).count()
}

/// Convert a decimal numeric literal to its stored f64 approximation, reproducing
/// PowerBASIC's literal-precision rule.
///
/// Without an explicit type suffix, a decimal-point literal with up to six
/// written digits is first rounded to Single precision (32-bit) and then
/// widened; 7-16 digits use Double precision; 17+ digits use Extended. The
/// returned f64 is only used for value-oriented consumers; the precision code
/// carried alongside it tells codegen whether to emit an f32, f64, or exact
/// x87 f80 constant. An explicit suffix (!, #, ##) forces the precision.
fn pb_float_value(num_str: &str, forced: Option<FloatPrec>) -> f64 {
    let parsed: f64 = num_str.parse().unwrap_or(0.0);
    match float_prec_code(num_str, forced) {
        0 => (parsed as f32) as f64,
        1 | 2 => parsed,
        _ => parsed,
    }
}

/// Precision class carried into the AST: 0=SINGLE, 1=DOUBLE, 2=EXT.
/// Explicit suffix wins; otherwise the CHM mantissa-width rule applies
/// (<=6 digits SINGLE, 7-16 DOUBLE, 17+ EXT).
fn float_prec_code(num_str: &str, forced: Option<FloatPrec>) -> u8 {
    match forced {
        Some(FloatPrec::Single) => 0,
        Some(FloatPrec::Double) => 1,
        Some(FloatPrec::Ext) => 2,
        None => {
            let digits = mantissa_digit_count(num_str);
            if digits <= 6 {
                0
            } else if digits <= 16 {
                1
            } else {
                2
            }
        }
    }
}

pub struct Lexer {
    source: Vec<char>,
    pos: usize,
    line: usize,
    col: usize,
    file: Option<String>,
}

impl Lexer {
    pub fn new(source: &str, file: Option<&str>) -> Self {
        Lexer {
            source: source.chars().collect(),
            pos: 0,
            line: 1,
            col: 1,
            file: file.map(|s| s.to_string()),
        }
    }

    fn peek(&self) -> Option<char> {
        self.source.get(self.pos).copied()
    }

    fn peek_ahead(&self, offset: usize) -> Option<char> {
        self.source.get(self.pos + offset).copied()
    }

    fn advance(&mut self) -> Option<char> {
        let ch = self.source.get(self.pos).copied();
        if let Some(c) = ch {
            self.pos += 1;
            if c == '\n' {
                self.line += 1;
                self.col = 1;
            } else {
                self.col += 1;
            }
        }
        ch
    }

    fn skip_whitespace(&mut self) {
        while let Some(ch) = self.peek() {
            if ch == ' ' || ch == '\t' || ch == '\r' {
                self.advance();
            } else {
                break;
            }
        }
    }

    fn file_ref(&self) -> Option<&str> {
        self.file.as_deref()
    }

    fn make_located(&self, token: Token, start_line: usize, start_col: usize) -> Located {
        Located {
            token,
            line: start_line,
            col: start_col,
            file: self.file.clone(),
            raw: None,
        }
    }

    /// Tokenize all logical lines. Handles line continuations (`_` at end of line).
    pub fn tokenize(&mut self) -> PbResult<Vec<Located>> {
        let mut tokens = Vec::new();

        loop {
            self.skip_whitespace();

            let Some(ch) = self.peek() else {
                tokens.push(self.make_located(Token::Eof, self.line, self.col));
                break;
            };

            let start_line = self.line;
            let start_col = self.col;

            match ch {
                '\n' => {
                    self.advance();
                    // Only emit EOL if last token isn't already an EOL or we have tokens
                    if let Some(last) = tokens.last() {
                        if last.token != Token::Eol && last.token != Token::Eof {
                            tokens.push(self.make_located(Token::Eol, start_line, start_col));
                        }
                    }
                }

                // Comment
                '\'' => {
                    self.skip_to_eol();
                }

                // String literal
                '"' => {
                    let tok = self.read_string_literal(start_line, start_col)?;
                    // Trailing `$$` marks a WIDE (UTF-16) string literal:
                    // `"..."$$`.  Consume the two dollar signs and upgrade
                    // the token (CHW WSTRING_Data_Type; batch280).
                    if self.peek() == Some('$') {
                        self.advance();
                        if self.peek() == Some('$') {
                            self.advance();
                            let Located {
                                token,
                                line,
                                col,
                                file,
                                raw,
                            } = tok;
                            tokens.push(Located {
                                token: match token {
                                    Token::StringLiteral(s) => Token::WideStringLiteral(s),
                                    other => other,
                                },
                                line,
                                col,
                                file,
                                raw,
                            });
                        } else {
                            tokens.push(tok);
                        }
                    } else {
                        tokens.push(tok);
                    }
                }

                // Hash: could be #INCLUDE, #COMPILE, etc., or file number prefix
                '#' => {
                    self.advance();
                    // Check if followed by an alpha character (preprocessor directive)
                    if let Some(next) = self.peek() {
                        if next.is_ascii_alphabetic() {
                            let saved_pos = self.pos;
                            let saved_line = self.line;
                            let saved_col = self.col;
                            let word = self.read_word();
                            let tok = match word.to_uppercase().as_str() {
                                "INCLUDE" => Some(Token::HashInclude),
                                "COMPILE" => Some(Token::HashCompile),
                                "DIM" => Some(Token::HashDim),
                                "IF" => Some(Token::HashIf),
                                "ELSEIF" => Some(Token::HashElseIf),
                                "ELSE" => Some(Token::HashElse),
                                "ENDIF" => Some(Token::HashEndIf),
                                "REGISTER" => Some(Token::HashRegister),
                                "DEBUG" => Some(Token::HashDebug),
                                "LINK" => Some(Token::HashLink),
                                _ => None,
                            };
                            if let Some(tok) = tok {
                                tokens.push(self.make_located(tok, start_line, start_col));
                            } else {
                                // Not a known directive — rewind and emit just Hash
                                self.pos = saved_pos;
                                self.line = saved_line;
                                self.col = saved_col;
                                tokens.push(self.make_located(Token::Hash, start_line, start_col));
                            }
                        } else {
                            tokens.push(self.make_located(Token::Hash, start_line, start_col));
                        }
                    } else {
                        tokens.push(self.make_located(Token::Hash, start_line, start_col));
                    }
                }

                // Percent constant
                '%' => {
                    self.advance();
                    let name = self.read_word();
                    if name.is_empty() {
                        return Err(PbError::lexer(
                            "Expected constant name after %",
                            self.file_ref(),
                            start_line,
                            start_col,
                        ));
                    }
                    // ENUM member compound names (CHW: `%EnumName.Member`):
                    // if a '.' is followed by an identifier char, fold it into
                    // the constant name so the lookup key matches
                    // register_enum's "%NAME.MEMBER".  Plain equates (%X)
                    // never have a '.' after them, so this cannot mis-lex.
                    let mut full = name;
                    while self.peek() == Some('.') {
                        let saved = self.pos;
                        self.advance(); // consume '.'
                        let member = self.read_word();
                        if member.is_empty() {
                            self.pos = saved; // not a member - leave '.' alone
                            break;
                        }
                        full.push('.');
                        full.push_str(&member);
                    }
                    tokens.push(self.make_located(
                        Token::PercentConstant(format!("%{}", full.to_uppercase())),
                        start_line,
                        start_col,
                    ));
                }

                // Ampersand: could be &H hex, &B binary, &O octal literal, or string concat
                '&' => {
                    self.advance();
                    if let Some(next) = self.peek() {
                        if next == 'H' || next == 'h' {
                            // Hex literal: &H1F
                            self.advance(); // consume 'H'
                            let tok = self.read_hex_literal(start_line, start_col)?;
                            tokens.push(tok);
                        } else if next == 'B' || next == 'b' {
                            // Binary literal: &B010101
                            self.advance(); // consume 'B'
                            let tok = self.read_binary_literal(start_line, start_col)?;
                            tokens.push(tok);
                        } else if next == 'O' || next == 'o' {
                            // Octal literal: &O77
                            self.advance(); // consume 'O'
                            let tok = self.read_octal_literal(start_line, start_col)?;
                            tokens.push(tok);
                        } else if next.is_ascii_digit() {
                            // José Roca headers spell a zero flag as `&0???`
                            // (ShObjIdl.inc TSF_NORMAL / TSF_FAIL_EXIST).  The
                            // value is zero regardless of the base; consume the
                            // trailing `?` placeholders so the expression parser
                            // does not see a stray Ampersand.
                            let saved = self.pos;
                            let mut digits = String::new();
                            while let Some(c) = self.peek() {
                                if c.is_ascii_digit() {
                                    digits.push(c);
                                    self.advance();
                                } else {
                                    break;
                                }
                            }
                            if self.peek() == Some('?') {
                                while self.peek() == Some('?') {
                                    self.advance();
                                }
                                let value = digits.parse::<i64>().unwrap_or(0);
                                tokens.push(self.make_located(
                                    Token::IntegerLiteral(value),
                                    start_line,
                                    start_col,
                                ));
                            } else {
                                self.pos = saved;
                                tokens.push(self.make_located(
                                    Token::Ampersand,
                                    start_line,
                                    start_col,
                                ));
                            }
                        } else {
                            tokens.push(self.make_located(Token::Ampersand, start_line, start_col));
                        }
                    } else {
                        tokens.push(self.make_located(Token::Ampersand, start_line, start_col));
                    }
                }

                // Operators and delimiters
                '+' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Plus, start_line, start_col));
                }
                '-' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Minus, start_line, start_col));
                }
                '*' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Star, start_line, start_col));
                }
                '/' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Slash, start_line, start_col));
                }
                '\\' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Backslash, start_line, start_col));
                }
                '^' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Caret, start_line, start_col));
                }
                '=' => {
                    self.advance();
                    if self.peek() == Some('<') {
                        self.advance();
                        tokens.push(self.make_located(Token::Lte, start_line, start_col));
                    } else if self.peek() == Some('>') {
                        self.advance();
                        tokens.push(self.make_located(Token::Gte, start_line, start_col));
                    } else {
                        tokens.push(self.make_located(Token::Eq, start_line, start_col));
                    }
                }
                '<' => {
                    self.advance();
                    // José Roca's headers spell the two-character operators
                    // with a space (`< =`, `> =`). PB treats them as a single
                    // comparison operator; accept horizontal whitespace here
                    // without swallowing a line break.
                    let saved_pos = self.pos;
                    let saved_line = self.line;
                    let saved_col = self.col;
                    while matches!(self.peek(), Some(' ') | Some('\t')) {
                        self.advance();
                    }
                    if self.peek() == Some('>') {
                        self.advance();
                        tokens.push(self.make_located(Token::Neq, start_line, start_col));
                    } else if self.peek() == Some('=') {
                        self.advance();
                        tokens.push(self.make_located(Token::Lte, start_line, start_col));
                    } else {
                        self.pos = saved_pos;
                        self.line = saved_line;
                        self.col = saved_col;
                        tokens.push(self.make_located(Token::Lt, start_line, start_col));
                    }
                }
                '>' => {
                    self.advance();
                    let saved_pos = self.pos;
                    let saved_line = self.line;
                    let saved_col = self.col;
                    while matches!(self.peek(), Some(' ') | Some('\t')) {
                        self.advance();
                    }
                    if self.peek() == Some('=') {
                        self.advance();
                        tokens.push(self.make_located(Token::Gte, start_line, start_col));
                    } else {
                        self.pos = saved_pos;
                        self.line = saved_line;
                        self.col = saved_col;
                        tokens.push(self.make_located(Token::Gt, start_line, start_col));
                    }
                }
                '(' => {
                    self.advance();
                    tokens.push(self.make_located(Token::LParen, start_line, start_col));
                }
                ')' => {
                    self.advance();
                    tokens.push(self.make_located(Token::RParen, start_line, start_col));
                }
                ',' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Comma, start_line, start_col));
                }
                ';' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Semicolon, start_line, start_col));
                }
                '?' => {
                    // PB official: `? txt$ [, style&, title$]` is the MSGBOX
                    // statement abbreviation (CHW msgbox_s.htm; PBWin compiles
                    // it to a real message box — batch 250 probe).  A run of
                    // ?'s is collapsed into one Question token; the old
                    // "Win32API equates use ??? suffix" comment was dead code
                    // (no real usage anywhere in the repo).
                    self.advance();
                    while self.peek() == Some('?') {
                        self.advance();
                    }
                    tokens.push(self.make_located(Token::Question, start_line, start_col));
                }
                '@' => {
                    // `@expr` — pointer dereference prefix (CHW PTR operator).
                    // Official headers use it in inline helper SUBs
                    // (`@CallbackEnviron.Version = 1`, WinNT.inc).  batch306.
                    self.advance();
                    tokens.push(self.make_located(Token::At, start_line, start_col));
                }
                '[' => {
                    self.advance();
                    tokens.push(self.make_located(Token::LBracket, start_line, start_col));
                }
                ']' => {
                    self.advance();
                    tokens.push(self.make_located(Token::RBracket, start_line, start_col));
                }
                '!' => {
                    // Inline-ASM shortcut: capture the rest of the line verbatim.
                    // Stop at a single quote (PB line comment) or semicolon (ASM
                    // comment) and skip the comment to end of line; stop at ':'
                    // (next statement). Inside double quotes neither is a comment.
                    self.advance();
                    let mut raw = String::new();
                    let mut in_str = false;
                    while let Some(ch) = self.peek() {
                        if ch == '"' {
                            in_str = !in_str;
                            raw.push(ch);
                            self.advance();
                            continue;
                        }
                        if !in_str && (ch == '\'' || ch == ';') {
                            while let Some(c2) = self.peek() {
                                if c2 == '\n' || c2 == '\r' {
                                    break;
                                }
                                self.advance();
                            }
                            break;
                        }
                        if !in_str && ch == ':' {
                            break;
                        }
                        if ch == '\n' || ch == '\r' {
                            break;
                        }
                        raw.push(ch);
                        self.advance();
                    }
                    tokens.push(self.make_located(
                        Token::AsmText(raw.trim_end().to_string()),
                        start_line,
                        start_col,
                    ));
                }
                ':' => {
                    self.advance();
                    tokens.push(self.make_located(Token::Colon, start_line, start_col));
                }
                '.' => {
                    self.advance();
                    if self.peek() == Some('.') {
                        self.advance();
                        tokens.push(self.make_located(Token::DotDot, start_line, start_col));
                    } else if self.peek().is_some_and(|c| c.is_ascii_digit()) {
                        // .3 → FloatLiteral(0.3) — leading dot float
                        let mut num_str = String::from("0.");
                        while let Some(ch) = self.peek() {
                            if ch.is_ascii_digit() {
                                num_str.push(ch);
                                self.advance();
                            } else {
                                break;
                            }
                        }
                        let forced = self.forced_float_prec();
                        self.consume_numeric_suffix();
                        let val: f64 = pb_float_value(&num_str, forced);
                        let prec = float_prec_code(&num_str, forced);
                        tokens.push(self.make_located(
                            Token::FloatLiteral(val, num_str, prec),
                            start_line,
                            start_col,
                        ));
                    } else {
                        tokens.push(self.make_located(Token::Dot, start_line, start_col));
                    }
                }

                // Numeric literal
                c if c.is_ascii_digit() => {
                    let tok = self.read_number(start_line, start_col)?;
                    tokens.push(tok);
                }

                // Identifier or keyword (starts with alpha or underscore)
                c if c.is_ascii_alphabetic() || c == '_' => {
                    let tok = self.read_identifier_or_keyword(start_line, start_col)?;
                    // Handle line continuation: _\n at end of line
                    if tok.token == Token::Underscore {
                        // This was a lone underscore; check if it's line continuation
                        self.skip_whitespace();
                        if self.peek() == Some('\n') {
                            self.advance(); // consume the newline, continuation
                            continue;
                        }
                        // Otherwise just treat as underscore token
                        tokens.push(tok);
                    } else {
                        tokens.push(tok);
                    }
                }

                // Dollar sign: string equate ($CRLF) or wide equate ($$NUL)
                '$' => {
                    self.advance();
                    // Wide variant: $$ prefix (returns Word, not string)
                    let wide = if self.peek() == Some('$') {
                        self.advance();
                        true
                    } else {
                        false
                    };
                    // Check if it's a string equate like $CRLF
                    let word = self.read_word();
                    if !word.is_empty() {
                        let prefix = if wide { "$$" } else { "$" };
                        tokens.push(self.make_located(
                            Token::Identifier(format!("{}{}", prefix, word.to_uppercase())),
                            start_line,
                            start_col,
                        ));
                    } else {
                        // bare $ (or $$) -- probably error, skip
                        continue;
                    }
                }

                // Skip unknown characters
                _ => {
                    self.advance();
                }
            }
        }

        Ok(tokens)
    }

    fn skip_to_eol(&mut self) {
        while let Some(ch) = self.peek() {
            if ch == '\n' {
                break;
            }
            self.advance();
        }
    }

    fn read_word(&mut self) -> String {
        let mut word = String::new();
        while let Some(ch) = self.peek() {
            if ch.is_ascii_alphanumeric() || ch == '_' {
                word.push(ch);
                self.advance();
            } else {
                break;
            }
        }
        word
    }

    fn read_string_literal(&mut self, start_line: usize, start_col: usize) -> PbResult<Located> {
        self.advance(); // consume opening "
        let mut s = String::new();
        loop {
            match self.peek() {
                Some('"') => {
                    self.advance();
                    // Check for escaped quote ""
                    if self.peek() == Some('"') {
                        s.push('"');
                        self.advance();
                    } else {
                        break;
                    }
                }
                Some('\n') | None => {
                    // Unterminated string — allow it, PB is lenient
                    break;
                }
                Some(ch) => {
                    s.push(ch);
                    self.advance();
                }
            }
        }
        Ok(self.make_located(Token::StringLiteral(s), start_line, start_col))
    }

    fn read_hex_literal(&mut self, start_line: usize, start_col: usize) -> PbResult<Located> {
        let mut hex = String::new();
        while let Some(ch) = self.peek() {
            if ch.is_ascii_hexdigit() {
                hex.push(ch);
                self.advance();
            } else {
                break;
            }
        }
        // Consume optional type suffixes: &, &&, %%
        self.consume_numeric_suffix();

        if hex.is_empty() {
            return Err(PbError::lexer(
                "Expected hex digits after &H",
                self.file_ref(),
                start_line,
                start_col,
            ));
        }
        let value = i64::from_str_radix(&hex, 16).unwrap_or(0);
        Ok(self.make_located(Token::IntegerLiteral(value), start_line, start_col))
    }

    fn read_binary_literal(&mut self, start_line: usize, start_col: usize) -> PbResult<Located> {
        let mut bits = String::new();
        while let Some(ch) = self.peek() {
            if ch == '0' || ch == '1' {
                bits.push(ch);
                self.advance();
            } else {
                break;
            }
        }
        self.consume_numeric_suffix();
        if bits.is_empty() {
            // Treat &B with no digits as 0
            return Ok(self.make_located(Token::IntegerLiteral(0), start_line, start_col));
        }
        let value = i64::from_str_radix(&bits, 2).unwrap_or(0);
        Ok(self.make_located(Token::IntegerLiteral(value), start_line, start_col))
    }

    fn read_octal_literal(&mut self, start_line: usize, start_col: usize) -> PbResult<Located> {
        let mut oct = String::new();
        while let Some(ch) = self.peek() {
            if ('0'..='7').contains(&ch) {
                oct.push(ch);
                self.advance();
            } else {
                break;
            }
        }
        self.consume_numeric_suffix();
        if oct.is_empty() {
            return Ok(self.make_located(Token::IntegerLiteral(0), start_line, start_col));
        }
        let value = i64::from_str_radix(&oct, 8).unwrap_or(0);
        Ok(self.make_located(Token::IntegerLiteral(value), start_line, start_col))
    }

    fn read_number(&mut self, start_line: usize, start_col: usize) -> PbResult<Located> {
        let mut num_str = String::new();
        let mut is_float = false;

        // Read integer part
        while let Some(ch) = self.peek() {
            if ch.is_ascii_digit() {
                num_str.push(ch);
                self.advance();
            } else {
                break;
            }
        }

        // Check for decimal point
        if self.peek() == Some('.') {
            // Make sure it's not `..` (range)
            if self.peek_ahead(1) != Some('.') {
                is_float = true;
                num_str.push('.');
                self.advance();
                while let Some(ch) = self.peek() {
                    if ch.is_ascii_digit() {
                        num_str.push(ch);
                        self.advance();
                    } else {
                        break;
                    }
                }
            }
        }

        // Scientific notation: 1.5E-9 / 1E5 / 1.0E+20 (CHW numeric literals).
        // Only consume when an exponent actually follows (e/E + optional sign
        // + digits), so "1.0E" followed by an identifier is left untouched.
        if let Some('e') | Some('E') = self.peek() {
            let after = self.peek_ahead(1);
            let after2 = match after {
                Some('+') | Some('-') => self.peek_ahead(2),
                other => other,
            };
            if after2.is_some_and(|c| c.is_ascii_digit()) {
                is_float = true;
                num_str.push(self.peek().unwrap());
                self.advance();
                if matches!(self.peek(), Some('+') | Some('-')) {
                    num_str.push(self.peek().unwrap());
                    self.advance();
                }
                while let Some(ch) = self.peek() {
                    if ch.is_ascii_digit() {
                        num_str.push(ch);
                        self.advance();
                    } else {
                        break;
                    }
                }
            }
        }

        // Consume type suffix
        let forced = self.forced_float_prec();
        self.consume_numeric_suffix();

        if is_float {
            let val: f64 = pb_float_value(&num_str, forced);
            let prec = float_prec_code(&num_str, forced);
            Ok(self.make_located(
                Token::FloatLiteral(val, num_str, prec),
                start_line,
                start_col,
            ))
        } else {
            let val: i64 = num_str.parse().unwrap_or(0);
            Ok(self.make_located(Token::IntegerLiteral(val), start_line, start_col))
        }
    }

    /// Peek an explicit float type suffix (!, #, ##) without consuming it.
    /// Returns None when no float-forcing suffix is present.
    /// Currency literals (`@` CUR / `@@` CURRENCYX) are fixed-point decimals
    /// in PBWin and must not go through the <=6-digit default SINGLE rule:
    /// 245.565@@ as f32 became 245.56500244 and FORMAT$ printed 245.57
    /// instead of PBWin's 245.56 (batch31 010).  Parse them as DOUBLE;
    /// pb_format_currency applies PBWin's decimal ties-to-even rounding.
    fn forced_float_prec(&self) -> Option<FloatPrec> {
        match self.peek() {
            Some('!') => Some(FloatPrec::Single),
            Some('#') => {
                if self.peek_ahead(1) == Some('#') {
                    Some(FloatPrec::Ext)
                } else {
                    Some(FloatPrec::Double)
                }
            }
            Some('@') => Some(FloatPrec::Double),
            _ => None,
        }
    }

    /// Consume numeric literal suffixes like ##, &&, %%, &, !, #, @, @@
    fn consume_numeric_suffix(&mut self) {
        match self.peek() {
            Some('#') => {
                self.advance();
                if self.peek() == Some('#') {
                    self.advance(); // ##
                }
            }
            Some('&') => {
                self.advance();
                if self.peek() == Some('&') {
                    self.advance(); // &&
                }
            }
            Some('%') => {
                self.advance();
                if self.peek() == Some('%') {
                    self.advance(); // %%
                }
            }
            Some('!') => {
                self.advance();
            }
            Some('@') => {
                self.advance();
                if self.peek() == Some('@') {
                    self.advance(); // @@
                }
            }
            Some('?') => {
                // Some Win32API equates use ??? suffix
                while self.peek() == Some('?') {
                    self.advance();
                }
            }
            _ => {}
        }
    }

    fn read_identifier_or_keyword(
        &mut self,
        start_line: usize,
        start_col: usize,
    ) -> PbResult<Located> {
        let mut word = String::new();

        // Read the base word
        while let Some(ch) = self.peek() {
            if ch.is_ascii_alphanumeric() || ch == '_' {
                word.push(ch);
                self.advance();
            } else {
                break;
            }
        }

        // Check for line continuation: bare underscore at end of line
        if word == "_" {
            return Ok(self.make_located(Token::Underscore, start_line, start_col));
        }

        // Check for type suffix on identifier.
        // batch31: `#` immediately after a file-I/O statement keyword is the
        // file-number marker, not a DOUBLE suffix: Both_Snippets_Associative_Arrays
        // writes `CLOSE#lngFile` (and the corpus also has PRINT#/INPUT#/WRITE#).
        // PB/Win tokenises `CLOSE#` as the keyword + `#`.  Without this guard the
        // word became Identifier("CLOSE#") -> "unknown statement/subroutine".
        let upper_word = word.to_ascii_uppercase();
        let file_io_keyword = matches!(
            upper_word.as_str(),
            "PRINT" | "CLOSE" | "INPUT" | "WRITE" | "FLUSH" | "SEEK" | "SETEOF" | "LOCK" | "UNLOCK"
        );
        let suffix = match self.peek() {
            Some('#') if file_io_keyword => "",
            Some('#') if !matches!(self.peek_ahead(1), Some(c) if c.is_ascii_digit()) => {
                self.advance();
                if self.peek() == Some('#') {
                    self.advance();
                    "##"
                } else {
                    "#"
                }
            }
            Some('&') => {
                self.advance();
                if self.peek() == Some('&') {
                    self.advance();
                    "&&"
                } else {
                    "&"
                }
            }
            Some('%') => {
                self.advance();
                if self.peek() == Some('%') {
                    self.advance();
                    "%%"
                } else {
                    "%"
                }
            }
            Some('!') => {
                self.advance();
                "!"
            }
            Some('@') => {
                self.advance();
                if self.peek() == Some('@') {
                    self.advance();
                    "@@"
                } else {
                    "@"
                }
            }
            Some('$') => {
                self.advance();
                if self.peek() == Some('$') {
                    self.advance();
                    "$$"
                } else {
                    "$"
                }
            }
            Some('?') => {
                // PB numeric type suffix on a function/identifier:
                // `?`=BYTE, `??`=WORD, `???`=DWORD, `????`=QUAD.
                // `BITS???(-1)` is the common WinAPI spelling.
                let mut n = 0;
                while self.peek() == Some('?') && n < 4 {
                    self.advance();
                    n += 1;
                }
                match n {
                    1 => "?",
                    2 => "??",
                    3 => "???",
                    _ => "????",
                }
            }
            _ => "",
        };

        let full_name = if suffix.is_empty() {
            word.clone()
        } else {
            format!("{}{}", word, suffix)
        };

        // Check if it's a keyword (only if no suffix)
        if suffix.is_empty() {
            if let Some(kw) = Token::from_keyword(&word) {
                return Ok(self.make_located(kw, start_line, start_col));
            }
        }

        // Check special REM comment
        if suffix.is_empty() && word.to_uppercase() == "REM" {
            self.skip_to_eol();
            return Ok(self.make_located(Token::Eol, start_line, start_col));
        }

        let mut located = self.make_located(
            Token::Identifier(full_name.to_uppercase()),
            start_line,
            start_col,
        );
        // Keep the SOURCE spelling (base name, without the type suffix):
        // external symbols are matched case-sensitively by the linker and by
        // GetProcAddress, so a DECLARE without ALIAS must import exactly what
        // the programmer wrote.
        located.raw = Some(word.clone());
        Ok(located)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_basic_tokens() {
        let mut lexer = Lexer::new("GLOBAL X AS LONG\n", None);
        let tokens = lexer.tokenize().unwrap();
        assert!(matches!(tokens[0].token, Token::Global));
        assert!(matches!(tokens[1].token, Token::Identifier(ref s) if s == "X"));
        assert!(matches!(tokens[2].token, Token::As));
        assert!(matches!(tokens[3].token, Token::Long));
    }

    #[test]
    fn test_type_suffix() {
        let mut lexer = Lexer::new("Cash#(i) = 0\n", None);
        let tokens = lexer.tokenize().unwrap();
        assert!(matches!(tokens[0].token, Token::Identifier(ref s) if s == "CASH#"));
    }

    #[test]
    fn test_string_literal() {
        let mut lexer = Lexer::new("PRINT \"hello world\"\n", None);
        let tokens = lexer.tokenize().unwrap();
        assert!(matches!(tokens[0].token, Token::Print));
        assert!(matches!(tokens[1].token, Token::StringLiteral(ref s) if s == "hello world"));
    }

    #[test]
    fn test_hex_literal() {
        let mut lexer = Lexer::new("%X = &H00000004&\n", None);
        let tokens = lexer.tokenize().unwrap();
        assert!(matches!(tokens[0].token, Token::PercentConstant(ref s) if s == "%X"));
        assert!(matches!(tokens[1].token, Token::Eq));
        assert!(matches!(tokens[2].token, Token::IntegerLiteral(4)));
    }

    #[test]
    fn test_line_continuation() {
        let mut lexer = Lexer::new("A = 1 + _\n  2\n", None);
        let tokens = lexer.tokenize().unwrap();
        // Should produce: Identifier(A), Eq, IntegerLiteral(1), Plus, IntegerLiteral(2), Eol
        let non_eol: Vec<_> = tokens
            .iter()
            .filter(|t| !matches!(t.token, Token::Eol | Token::Eof))
            .collect();
        assert_eq!(non_eol.len(), 5); // A = 1 + 2
    }

    /// Identifiers match case-insensitively (upper-cased token) but keep the
    /// source spelling in `raw` for case-sensitive external symbols.
    #[test]
    fn test_identifier_keeps_source_spelling() {
        let mut lexer = Lexer::new("DECLARE FUNCTION GetTickCount LIB \"KERNEL32.DLL\"\n", None);
        let tokens = lexer.tokenize().unwrap();
        let ident = tokens
            .iter()
            .find(|t| matches!(t.token, Token::Identifier(_)))
            .unwrap();
        assert!(matches!(ident.token, Token::Identifier(ref s) if s == "GETTICKCOUNT"));
        assert_eq!(ident.raw.as_deref(), Some("GetTickCount"));
    }

    /// The type suffix belongs to the PB name, not to the external symbol.
    #[test]
    fn test_identifier_raw_excludes_type_suffix() {
        let mut lexer = Lexer::new(
            "DECLARE FUNCTION GetTickCount?? LIB \"KERNEL32.DLL\"\n",
            None,
        );
        let tokens = lexer.tokenize().unwrap();
        let ident = tokens
            .iter()
            .find(|t| matches!(t.token, Token::Identifier(_)))
            .unwrap();
        assert!(matches!(ident.token, Token::Identifier(ref s) if s == "GETTICKCOUNT??"));
        assert_eq!(ident.raw.as_deref(), Some("GetTickCount"));
    }
}
