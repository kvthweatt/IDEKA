"""Manual translation of the C varargs left as #warn by cit.py in the TinyCC output.
usage: manual_va.py <dir with the cit output of tcc.c>"""
import os, sys
d = sys.argv[1]

def load(n):
    return open(os.path.join(d, n)).read()

def save(n, s):
    open(os.path.join(d, n), "w").write(s)

def rep(s, old, new, count):
    assert s.count(old) == count, (old[:70], s.count(old), count)
    return s.replace(old, new)

FILL = '''    long[TCC_VA_MAX] va_slots;
    int va_i = 0;
    while (va_i < sizeof(...) & va_i < TCC_VA_MAX)
    {
        va_slots[va_i] = ...[va_i];
        va_i++;
    };
    tcc_va_open(ap, va_slots);
'''
START = '    #warn "__builtin_va_start(ap, %s); C varargs, manual translation needed";\n'
END = '    #warn "__builtin_va_end(ap); C varargs, manual translation needed";\n'

s = load("tcc.idk")
s = rep(s, '''cdecl _tcc_error_noabort(char* fmt, ...) -> int;
cdecl _tcc_error(char* fmt, ...) -> void;
cdecl _tcc_warning(char* fmt, ...) -> void;
''', '''// The variadic functions below use IDEKA's packed variadic ABI (no cdecl), so their arguments
// are read with sizeof(...) and ...[i]. The C code hands them on as a va_list: tcc_va_open
// builds one whose overflow area holds every argument in order, which is where the x86-64
// System V ABI reads arguments once the register save area counts as used up.
#def TCC_VA_MAX 64;
cdecl tcc_va_open(__va_list_tag* ap, long* slots) -> void
{
    ap.gp_offset = 48;
    ap.fp_offset = 304;
    ap.overflow_arg_area = (void*)slots;
    ap.reg_save_area = (void*)slots;
};
def _tcc_error_noabort(char* fmt, ...) -> int;
def _tcc_error(char* fmt, ...) -> void;
def _tcc_warning(char* fmt, ...) -> void;
''', 1)
s = rep(s, 'cdecl cstr_printf(CString* cs, char* fmt, ...) -> int;', 'def cstr_printf(CString* cs, char* fmt, ...) -> int;', 1)
save("tcc.idk", s)

s = load("libtcc_c.idk")
for n in ("_tcc_error_noabort", "_tcc_error", "_tcc_warning"):
    s = rep(s, "cdecl %s(char* fmt, ...)" % n, "def %s(char* fmt, ...)" % n, 1)
s = rep(s, START % "fmt", FILL, 3)
s = rep(s, END, "", 2)
save("libtcc_c.idk", s)

s = load("tccpp.idk")
s = rep(s, "cdecl tok_print(int* str, char* msg, ...)", "def tok_print(int* str, char* msg, ...)", 2)
s = rep(s, "cdecl cstr_printf(CString* cstr, char* fmt, ...)", "def cstr_printf(CString* cstr, char* fmt, ...)", 1)
s = rep(s, '        #warn "__builtin_va_copy(v, ap); C varargs, manual translation needed";\n', "        v[0] = ap[0];\n", 1)
s = rep(s, '        #warn "__builtin_va_end(v); C varargs, manual translation needed";\n', "", 1)
s = rep(s, START % "fmt", FILL, 1)
s = rep(s, START % "msg", FILL, 1)
s = rep(s, END, "", 2)
save("tccpp.idk", s)

s = load("tccrun.idk")
s = rep(s, "cdecl rt_printf(char* fmt, ...)", "def rt_printf(char* fmt, ...)", 1)
s = rep(s, "cdecl rt_error(rt_frame* f, char* fmt, ...)", "def rt_error(rt_frame* f, char* fmt, ...)", 1)
s = rep(s, START % "fmt", FILL, 2)
s = rep(s, END, "", 2)
save("tccrun.idk", s)
