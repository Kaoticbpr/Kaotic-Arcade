"""Wine compatibility for GTee Clubhouse's own Python (part of the KaoticBPR Golden Tee Linux kit).

Clubhouse is written for Windows and checks a few things that Wine answers differently. This file is
loaded by Clubhouse's Python at start and corrects those answers in memory. No Clubhouse file is changed.

1. File permissions: Wine cannot store "protected" single-owner permissions, so Clubhouse would refuse
   its own private folders. The launcher keeps those folders owner-only (chmod 700) on the Linux side.
2. Process checks: Wine wants one more read-only right for a query Clubhouse makes.
3. Password files for the game database: Wine reports them as owned by the system, not by you.
4. Exit button: under Wine an open file does not show lines added later, so the exit was never seen.
5. Speed: the same parent folders are checked thousands of times per start; each answer is kept 30 s.
"""
import ctypes
import importlib.abc
import importlib.util
import pathlib
import re
import stat
import sys
import threading
import time

_WinDLL = ctypes.WinDLL


# ---------- 1-3: Windows calls ----------
def _descriptor_control(call, *args):
    ok = call(*args)
    if ok:
        ctypes.cast(args[1], ctypes.POINTER(ctypes.c_uint16))[0] |= 0x1000      # SE_DACL_PROTECTED
    return ok


def _acl_information(call, *args):
    ok = call(*args)
    if ok and args[3] == 2:                                                    # AclSizeInformation
        ctypes.cast(args[1], ctypes.POINTER(ctypes.c_uint32))[0] = 1            # one entry: the owner
    return ok


def _open_process(call, *args):
    access = int(args[0])
    if access & 0x101000 == 0x101000:           # QUERY_LIMITED_INFORMATION | SYNCHRONIZE
        access |= 0x400                         # QUERY_INFORMATION, still read-only
    return call(access, *args[1:])


_PRIVATE = re.compile(
    r"c:\\gteeclubhouse\\maintenance\\runtime\\(?:"
    r"database\\[0-9]{4,5}\\gt_session9_db_[0-9a-f]{32}\\(?:game-pgpass|admin-pgpass|init-password)"
    r"|owned\\[0-9a-f]{32}\\root\\probe\\\.pgpass)")
_state = threading.local()


def _current_user():
    """(buffer, SID pointer) of the user running this process, or None."""
    advapi = _WinDLL("advapi32", use_last_error=True)
    kernel = _WinDLL("kernel32", use_last_error=True)
    kernel.GetCurrentProcess.restype = ctypes.c_void_p
    advapi.OpenProcessToken.argtypes = [ctypes.c_void_p, ctypes.c_uint32, ctypes.POINTER(ctypes.c_void_p)]
    advapi.GetTokenInformation.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_uint32,
                                           ctypes.POINTER(ctypes.c_uint32)]
    kernel.CloseHandle.argtypes = [ctypes.c_void_p]
    token = ctypes.c_void_p()
    if not advapi.OpenProcessToken(kernel.GetCurrentProcess(), 0x0008, ctypes.byref(token)):
        return None
    try:
        size = ctypes.c_uint32()
        advapi.GetTokenInformation(token, 1, None, 0, ctypes.byref(size))
        if not size.value:
            return None
        buffer = ctypes.create_string_buffer(size.value)
        if not advapi.GetTokenInformation(token, 1, buffer, size.value, ctypes.byref(size)):
            return None
        sid = ctypes.cast(buffer, ctypes.POINTER(ctypes.c_void_p))[0]
        return (buffer, ctypes.c_void_p(sid)) if sid else None
    finally:
        kernel.CloseHandle(token)


def _named_security_info(call, *args):
    result = call(*args)
    name = args[0].decode("utf-8", "replace") if isinstance(args[0], bytes) else str(args[0])
    private = result == 0 and _PRIVATE.fullmatch(name.replace("/", "\\").casefold())
    _state.user = _current_user() if private else None
    return result


def _sid_to_string(call, *args):
    ok = call(*args)
    user = getattr(_state, "user", None)
    if ok and user:
        text = ctypes.cast(args[1], ctypes.POINTER(ctypes.c_wchar_p))[0]
        if text == "S-1-5-18":                  # "LocalSystem" on one of the password files above
            old = ctypes.cast(args[1], ctypes.POINTER(ctypes.c_void_p))[0]
            ok = call(user[1], args[1])
            if ok:
                free = _WinDLL("kernel32", use_last_error=True).LocalFree
                free.argtypes, free.restype = [ctypes.c_void_p], ctypes.c_void_p
                free(old)
    return ok


_HOOKS = {
    ("advapi32", "GetSecurityDescriptorControl"): _descriptor_control,
    ("advapi32", "GetAclInformation"): _acl_information,
    ("advapi32", "GetNamedSecurityInfoW"): _named_security_info,
    ("advapi32", "ConvertSidToStringSidW"): _sid_to_string,
    ("kernel32", "OpenProcess"): _open_process,
}


class _Function:
    """A DLL function with a hook around it; argtypes/restype still reach the real function."""

    def __init__(self, target, hook):
        object.__setattr__(self, "_target", target)
        object.__setattr__(self, "_hook", hook)

    def __call__(self, *args):
        return self._hook(self._target, *args)

    def __getattr__(self, name):
        return getattr(self._target, name)

    def __setattr__(self, name, value):
        setattr(self._target, name, value)


class _Library:
    def __init__(self, dll, name):
        object.__setattr__(self, "_dll", dll)
        object.__setattr__(self, "_name", name.lower().removesuffix(".dll"))

    def __getattr__(self, name):
        target = getattr(self._dll, name)
        hook = _HOOKS.get((self._name, name))
        return _Function(target, hook) if hook else target

    def __setattr__(self, name, value):
        setattr(self._dll, name, value)


def _win_dll(name, *args, **kwargs):
    return _Library(_WinDLL(name, *args, **kwargs), str(name))


ctypes.WinDLL = _win_dll


# ---------- 4: exit button ----------
def _fix_exit(module):
    reader = module.EscapeReader
    original = reader.requested

    def requested(self):
        if not self.seen:
            try:
                self.stream.seek(self.offset)
            except Exception:
                pass
        return original(self)

    reader.requested = requested


# ---------- 5: speed ----------
_real_lstat = pathlib.Path.lstat
_known = {}


def _lstat(self):
    if not getattr(_state, "folder_check", 0):
        return _real_lstat(self)
    key, now = str(self), time.monotonic()
    hit = _known.get(key)
    if hit and now - hit[0] < 30:
        return hit[1]
    info = _real_lstat(self)
    # keep ordinary folders only: files, links and errors are looked up every time
    if stat.S_ISDIR(info.st_mode) and not getattr(info, "st_file_attributes", 0) & 0x400:
        _known[key] = (now, info)
    return info


pathlib.Path.lstat = _lstat


def _speed_up(name):
    def patch(module):
        original = getattr(module, name)

        def checked(*args, **kwargs):
            _state.folder_check = getattr(_state, "folder_check", 0) + 1
            try:
                return original(*args, **kwargs)
            finally:
                _state.folder_check -= 1

        setattr(module, name, checked)
    return patch


_PATCHES = {
    "escape_observer": _fix_exit,
    "db_common": _speed_up("no_reparse"),
    "game_location": _speed_up("external"),
}


class _Finder(importlib.abc.MetaPathFinder):
    """Applies the patches above right after Clubhouse loads one of those modules."""

    def find_spec(self, name, path=None, target=None):
        patch = _PATCHES.get(name)
        if not patch:
            return None
        sys.meta_path.remove(self)
        try:
            spec = importlib.util.find_spec(name)
        finally:
            sys.meta_path.insert(0, self)
        if spec and spec.loader:
            run = spec.loader.exec_module

            def exec_module(module):
                run(module)
                try:
                    patch(module)
                except AttributeError:
                    pass                        # a newer Clubhouse works differently: leave it alone

            spec.loader.exec_module = exec_module
        return spec


sys.meta_path.insert(0, _Finder())
