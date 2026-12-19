import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

import 'update_source.dart';

/// Hands a checked installer to Windows.
abstract final class UpdateInstaller {
  /// Windows asks for permission, then KayCast closes, is replaced and
  /// opens again (`IsUpdate` in installer/kaycast.iss).
  static Future<void> run(File installer) async {
    final path = installer.path;
    final started = await Isolate.run(() => _shellExecute(
          path,
          '/SILENT /SUPPRESSMSGBOXES /NORESTART /UPDATE=1',
        ));
    if (!started) {
      throw const UpdateException('Choose Yes when Windows asks.');
    }
    exit(0);
  }

  /// `Process.start` cannot ask for administrator rights; this can. False
  /// when it did not start, for example when the user said No.
  static bool _shellExecute(String file, String parameters) {
    final open = DynamicLibrary.open('shell32.dll').lookupFunction<
        IntPtr Function(IntPtr, Pointer<Utf16>, Pointer<Utf16>, Pointer<Utf16>,
            Pointer<Utf16>, Int32),
        int Function(int, Pointer<Utf16>, Pointer<Utf16>, Pointer<Utf16>,
            Pointer<Utf16>, int)>('ShellExecuteW');
    return using((arena) =>
        open(
          0,
          'open'.toNativeUtf16(allocator: arena),
          file.toNativeUtf16(allocator: arena),
          parameters.toNativeUtf16(allocator: arena),
          nullptr,
          1, // SW_SHOWNORMAL
        ) >
        32);
  }
}
