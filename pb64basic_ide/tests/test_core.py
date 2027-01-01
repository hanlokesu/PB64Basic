from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from pb64basic_ide.app import split_arguments
from pb64basic_ide.core import (KEYWORDS, PB_STATEMENTS, atomic_write_text,
                          completion_context_ok, completion_items, completion_prefix,
                          decode_bytes, document_words, increment_version_text, output_path_for,
                          read_text, render_snippet, source_symbols, todos)


class CoreTests(unittest.TestCase):
    def test_gbk_round_trip_preserves_source_encoding_and_crlf(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "hello.bas"
            atomic_write_text(path, "PRINT \"中文\"\r\n", "gbk", "\r\n")
            text, encoding, newline = read_text(path)
            self.assertEqual(text, 'PRINT "中文"\n')
            self.assertEqual(encoding, "gbk")
            self.assertEqual(newline, "\r\n")
            self.assertEqual(path.read_bytes(), 'PRINT "中文"\r\n'.encode("gbk"))

    def test_utf8_bom_round_trip(self):
        text, encoding = decode_bytes(b'\xef\xbb\xbfPRINT "hello"\r\n', "x.bas")
        self.assertEqual(encoding, "utf-8-sig")
        self.assertIn("hello", text)

    def test_symbols_and_todos(self):
        source = "FUNCTION PBMAIN() AS LONG\n' TODO: check this\nEND FUNCTION\n"
        self.assertEqual(source_symbols(source)[0].name.upper(), "PBMAIN")
        self.assertEqual(todos(source)[0][1], "TODO")

    def test_output_types(self):
        with tempfile.TemporaryDirectory() as folder:
            path = str(Path(folder) / "library.bas")
            self.assertTrue(output_path_for(path, "x64", "#COMPILE DLL\n").endswith(".dll"))
            self.assertTrue(output_path_for(path, "x64", "#COMPILE SLL\n").endswith(".sll"))
            self.assertTrue(output_path_for(path, "x64", "#COMPILE EXE\n").endswith(".exe"))

    def test_windows_argument_parser_preserves_paths(self):
        args = split_arguments(r'"/I C:\A B\inc" "C:\D E\file name.bas" -O2')
        self.assertEqual(args, [r"/I C:\A B\inc", r"C:\D E\file name.bas", "-O2"])

    def test_increment_rc_and_pb_resource_versions(self):
        source = ("FILEVERSION 1,0,0,9\n"
                  'VALUE "FileVersion", "1.0.0.9"\n'
                  "#RESOURCE PRODUCTVERSION 2,0,0,4\n"
                  '#RESOURCE VERSION$ "ProductVersion", "02.00.0004"\n')
        updated, count = increment_version_text(source)
        self.assertEqual(count, 4)
        self.assertIn("FILEVERSION 1,0,0,10", updated)
        self.assertIn('"1.0.0.10"', updated)
        self.assertIn("#RESOURCE PRODUCTVERSION 2,0,0,5", updated)
        self.assertIn('"02.00.0005"', updated)

    def test_completion_vocabulary_covers_powerbasic(self):
        self.assertGreaterEqual(len(KEYWORDS), 580)
        self.assertGreaterEqual(len(PB_STATEMENTS), 510)
        for word in ("FUNCTION", "SUB", "THEN", "NEXT", "DWORD", "WSTRING", "#INCLUDE", "ARRAY SORT"):
            if word in PB_STATEMENTS:
                continue
            self.assertIn(word, KEYWORDS)
        for statement in ("CONTROL ADD BUTTON", "ARRAY SORT", "END IF", "GRAPHIC CIRCLE",
                          "GRAPHIC SCALE PIXELS", "MEMORY COPY", "MEMORY SWAP",
                          "MEMORY FILL", "XPRINT GET COLOR"):
            self.assertIn(statement, PB_STATEMENTS)
        for internal in ("DO_LOOP", "WHILE_WEND", "GET_STR", "PUT_WSTR", "GRAPHIC_CIRCLE",
                         "IMAGELIST_COUNT", "MEMORY_FILL", "XPRINT_SET_COLOR"):
            self.assertNotIn(internal, KEYWORDS)

    def test_completion_prefix_and_context(self):
        self.assertEqual(completion_prefix("    Fu"), "Fu")
        self.assertEqual(completion_prefix("PRINT CB."), "CB.")
        self.assertEqual(completion_prefix("x = 123"), "")
        self.assertTrue(completion_context_ok("x = fu"))
        self.assertTrue(completion_context_ok('x = "ok" + fu'))
        self.assertFalse(completion_context_ok('x = "fu'))
        self.assertFalse(completion_context_ok("' fu"))
        self.assertFalse(completion_context_ok("    ' comment fu"))
        self.assertFalse(completion_context_ok("    REM comment fu"))
        self.assertFalse(completion_context_ok("x = 1 : REM comment fu"))
        self.assertTrue(completion_context_ok("x = remark_value"))
        self.assertFalse(completion_context_ok("! mov eax, fu"))
        self.assertTrue(completion_context_ok('PRINT "REM fu" : fu'))

    def test_completion_ranking_and_snippets(self):
        fu = completion_items("fu")
        self.assertEqual(fu[0].display, "FUNCTION")
        self.assertEqual(fu[0].kind, "keyword")
        self.assertTrue(any(i.kind == "snippet" and "FUNCTION" in i.display for i in fu))

        for_prefix = completion_items("for")
        self.assertEqual(for_prefix[0].kind, "snippet")
        self.assertEqual(for_prefix[0].display, "FOR ... NEXT")
        self.assertTrue(any(i.display == "FOR" and i.kind == "keyword" for i in for_prefix))

        sel = completion_items("sel")
        self.assertTrue(any(i.kind == "snippet" and "SELECT CASE" in i.display for i in sel))

    def test_completion_includes_symbols_and_document_words(self):
        source = ("FUNCTION Foo(ByVal counter AS LONG)\n"
                  "    LOCAL total AS LONG\n"
                  "    total = counter + 1\n"
                  "    Foo = total\n"
                  "END FUNCTION\n")
        self.assertIn("counter", document_words(source))
        self.assertNotIn("FUNCTION", document_words(source))
        items = completion_items("fo", source)
        self.assertTrue(any(i.display == "Foo" and i.kind == "symbol" for i in items))
        words = completion_items("cou", source)
        self.assertTrue(any(i.display == "counter" and i.kind == "word" for i in words))

    def test_render_snippet_indents_and_places_cursor(self):
        template = "IF ${cursor} THEN\n    \nEND IF"
        text, pos = render_snippet(template, "    ")
        self.assertEqual(text, "IF  THEN\n        \n    END IF")
        self.assertEqual(text[:pos], "IF ")
        self.assertEqual(pos, 3)
        nested, npos = render_snippet("FOR i = 1 TO 10\n    ${cursor}\nNEXT i", "    ")
        self.assertEqual(nested, "FOR i = 1 TO 10\n        \n    NEXT i")
        self.assertEqual(nested[:npos], "FOR i = 1 TO 10\n        ")
        plain, pos = render_snippet("FOR i = 1 TO 10\nNEXT i")
        self.assertEqual(plain, "FOR i = 1 TO 10\nNEXT i")
        self.assertEqual(pos, len(plain))


if __name__ == "__main__":
    unittest.main()
