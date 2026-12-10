/* sum_x86.c - 32-bit companion for batch260_link_test.bas (i686 sweep).
   PB's default calling convention is SDECL (stdcall), so the i686 object
   must export the decorated symbol `_sum@8`; x64 keeps sum.obj. */
int __stdcall sum(int a, int b) { return a + b; }
