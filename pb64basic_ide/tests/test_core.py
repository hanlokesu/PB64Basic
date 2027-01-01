from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from pb64basic_ide.app import split_arguments
from pb64basic_ide.core import (atomic_write_text, decode_bytes, increment_version_text,
                          output_path_for, read_text, source_symbols, todos)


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


if __name__ == "__main__":
    unittest.main()
