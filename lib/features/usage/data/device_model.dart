import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// The model of this PC, such as `Dell Latitude 5420`; null when unknown.
/// Never the name the owner gave the PC.
Future<String?> readDeviceModel() async {
  if (!Platform.isWindows) return null;
  try {
    final maker = _bios('SystemManufacturer');
    // Lenovo keeps a part number in SystemProductName and the readable name
    // in SystemVersion.
    final model = maker?.toLowerCase() == 'lenovo'
        ? _bios('SystemVersion') ?? _bios('SystemProductName')
        : _bios('SystemProductName');
    return deviceModelName(maker, model);
  } on Object {
    return null; // Unknown: the usage counts go without it.
  }
}

/// A text value under the BIOS key that Windows fills from the firmware.
String? _bios(String name) {
  final read = DynamicLibrary.open('advapi32.dll').lookupFunction<
      Int32 Function(IntPtr, Pointer<Utf16>, Pointer<Utf16>, Uint32,
          Pointer<Uint32>, Pointer<Void>, Pointer<Uint32>),
      int Function(int, Pointer<Utf16>, Pointer<Utf16>, int, Pointer<Uint32>,
          Pointer<Void>, Pointer<Uint32>)>('RegGetValueW');
  return using((arena) {
    const bytes = 512;
    final data = arena<Uint16>(bytes ~/ 2);
    final size = arena<Uint32>()..value = bytes;
    final status = read(
      0x80000002.toSigned(32), // HKEY_LOCAL_MACHINE
      r'HARDWARE\DESCRIPTION\System\BIOS'.toNativeUtf16(allocator: arena),
      name.toNativeUtf16(allocator: arena),
      0x2, // RRF_RT_REG_SZ: text only
      nullptr,
      data.cast(),
      size,
    );
    return status == 0 ? data.cast<Utf16>().toDartString() : null;
  });
}

/// The device model for the usage counts, such as `Samsung SM-A145F` or
/// `Dell Latitude 5420`: [maker] and [model] as the system names them,
/// tidied. Null when neither says anything useful.
String? deviceModelName(String? maker, String? model) {
  final name = _clean(model);
  var brand = _clean(maker)?.replaceFirst(_company, '');
  if (brand != null && brand.isEmpty) brand = null;
  // samsung, LENOVO -> Samsung, Lenovo; HP and ASUSTeK stay as they are.
  if (brand != null &&
      (brand == brand.toLowerCase() ||
          (brand == brand.toUpperCase() && brand.length > 3))) {
    brand = brand[0].toUpperCase() + brand.substring(1).toLowerCase();
  }
  final full = name == null
      ? brand
      : brand == null || name.toLowerCase().startsWith(brand.toLowerCase())
          ? name
          : '$brand $name';
  if (full == null) return null;
  return full.length <= 60 ? full : full.substring(0, 60).trimRight();
}

/// "Inc.", "Co., Ltd." and the like at the end of a maker's name.
final _company = RegExp(
    r'([\s,]+(computer|inc|corp|corporation|co|ltd|limited|gmbh)\.?)+$',
    caseSensitive: false);

/// What PCs report when their maker left the field empty.
const _placeholders = {
  'to be filled by o.e.m.', 'to be filled by oem', 'system manufacturer',
  'system product name', 'system version', 'default string', 'o.e.m.', 'oem',
  'not applicable', 'not specified', 'none', 'unknown', 'invalid',
};

String? _clean(String? value) {
  final text = value?.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text == null || text.isEmpty) return null;
  return _placeholders.contains(text.toLowerCase()) ? null : text;
}
