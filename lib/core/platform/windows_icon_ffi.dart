import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

// ─── Win32 constants ───

/// WM_SETICON message ID.
const int _wmSetIcon = 0x0080;

/// ICON_BIG = 1 (taskbar, alt-tab).
const int _iconBig = 1;

/// ICON_SMALL = 0 (title bar).
const int _iconSmall = 0;

/// IMAGE_ICON = 1 for LoadImageW.
const int _imageIcon = 1;

/// LR_LOADFROMFILE = 0x0010 for LoadImageW.
const int _lrLoadFromFile = 0x0010;

/// LR_DEFAULTSIZE = 0x0040.
const int _lrDefaultSize = 0x0040;

// ─── Win32 typedefs ───

typedef _FindWindowNative =
    IntPtr Function(Pointer<Utf16> lpClassName, Pointer<Utf16> lpWindowName);
typedef _FindWindowDart =
    int Function(Pointer<Utf16> lpClassName, Pointer<Utf16> lpWindowName);

typedef _SendMessageNative =
    IntPtr Function(IntPtr hWnd, Uint32 msg, IntPtr wParam, IntPtr lParam);
typedef _SendMessageDart =
    int Function(int hWnd, int msg, int wParam, int lParam);

typedef _LoadImageNative =
    IntPtr Function(
      IntPtr hInst,
      Pointer<Utf16> name,
      Uint32 type,
      Int32 cx,
      Int32 cy,
      Uint32 fuLoad,
    );
typedef _LoadImageDart =
    int Function(
      int hInst,
      Pointer<Utf16> name,
      int type,
      int cx,
      int cy,
      int fuLoad,
    );

typedef _DestroyIconNative = Int32 Function(IntPtr hIcon);
typedef _DestroyIconDart = int Function(int hIcon);

// ─── Lazy-loaded function pointers ───

final _user32 = DynamicLibrary.open('user32.dll');

final _findWindow = _user32.lookupFunction<_FindWindowNative, _FindWindowDart>(
  'FindWindowW',
);

final _sendMessage = _user32
    .lookupFunction<_SendMessageNative, _SendMessageDart>('SendMessageW');

final _loadImage = _user32.lookupFunction<_LoadImageNative, _LoadImageDart>(
  'LoadImageW',
);

final _destroyIcon = _user32
    .lookupFunction<_DestroyIconNative, _DestroyIconDart>('DestroyIcon');

// ─── Public API ───

/// Finds the Flutter window handle (HWND) by its class name.
///
/// Returns 0 if the window is not found.
int findFlutterWindow() {
  final className = 'FLUTTER_RUNNER_WIN32_WINDOW'.toNativeUtf16();
  try {
    return _findWindow(className, nullptr);
  } finally {
    calloc.free(className);
  }
}

/// Loads an icon from a file path and sets it on the given [hwnd].
///
/// Sets both ICON_BIG (taskbar / alt-tab) and ICON_SMALL (title bar).
/// Returns the HICON handle so the caller can destroy it later.
int setIconFromFile(int hwnd, String icoFilePath) {
  final pathPtr = icoFilePath.toNativeUtf16();
  try {
    final hIcon = _loadImage(
      0, // no module — load from file
      pathPtr,
      _imageIcon,
      0, // default width
      0, // default height
      _lrLoadFromFile | _lrDefaultSize,
    );
    if (hIcon == 0) return 0;

    _sendMessage(hwnd, _wmSetIcon, _iconBig, hIcon);
    _sendMessage(hwnd, _wmSetIcon, _iconSmall, hIcon);
    return hIcon;
  } finally {
    calloc.free(pathPtr);
  }
}

/// Destroys a previously created HICON to free GDI resources.
void destroyIcon(int hIcon) {
  if (hIcon != 0) {
    _destroyIcon(hIcon);
  }
}

// ─── ICO format builder ───

/// Wraps raw PNG bytes in the Windows ICO container format.
///
/// The ICO format is:
/// - 6-byte header (reserved=0, type=1 for icon, count=1)
/// - 16-byte directory entry (width, height, colors, reserved, planes,
///   bits-per-pixel, data size, data offset)
/// - PNG data payload
///
/// This produces a single-image ICO that Windows can load with LoadImageW.
Uint8List wrapPngInIco(Uint8List pngBytes, {int width = 32, int height = 32}) {
  // ICO header: 6 bytes
  // Directory entry: 16 bytes
  // PNG payload: pngBytes.length
  const headerSize = 6;
  const entrySize = 16;
  const dataOffset = headerSize + entrySize;
  final totalSize = dataOffset + pngBytes.length;

  final buffer = ByteData(totalSize);

  // Header
  buffer.setUint16(0, 0, Endian.little); // reserved
  buffer.setUint16(2, 1, Endian.little); // type = ICO
  buffer.setUint16(4, 1, Endian.little); // image count = 1

  // Directory entry
  buffer.setUint8(6, width >= 256 ? 0 : width); // width (0 = 256)
  buffer.setUint8(7, height >= 256 ? 0 : height); // height (0 = 256)
  buffer.setUint8(8, 0); // color palette count
  buffer.setUint8(9, 0); // reserved
  buffer.setUint16(10, 1, Endian.little); // color planes
  buffer.setUint16(12, 32, Endian.little); // bits per pixel
  buffer.setUint32(14, pngBytes.length, Endian.little); // image data size
  buffer.setUint32(18, dataOffset, Endian.little); // offset to image data

  // Copy ICO header + directory into output
  final result = Uint8List(totalSize);
  result.setRange(0, dataOffset, buffer.buffer.asUint8List());
  // Append PNG payload
  result.setRange(dataOffset, totalSize, pngBytes);

  return result;
}
