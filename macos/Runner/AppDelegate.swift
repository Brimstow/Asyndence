import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  override func applicationDidFinishLaunching(_ notification: Notification) {
    let controller = mainFlutterWindow!.contentViewController as! FlutterViewController
    let channel = FlutterMethodChannel(
      name: "com.asyndence.platform/dock_icon",
      binaryMessenger: controller.engine.binaryMessenger
    )
    channel.setMethodCallHandler(handleDockIconCall)
  }

  private func handleDockIconCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "updateDockIcon":
      // TODO: Implement NSDockTile icon update
      // 1. Extract FlutterStandardTypedData from call.arguments
      // 2. Create NSImage(data:) from typed data's .data property
      // 3. Create NSImageView(image:) sized to the dock tile
      // 4. Assign to NSApp.dockTile.contentView
      // 5. Call NSApp.dockTile.display()
      result(nil)
    case "clearDockIcon":
      // TODO: Implement NSDockTile icon restore
      // 1. Set NSApp.dockTile.contentView = nil
      // 2. Call NSApp.dockTile.display() to restore default icon
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
