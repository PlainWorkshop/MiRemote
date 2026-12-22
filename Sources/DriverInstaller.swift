import AppKit

enum DriverInstaller {
 static let target = "/Library/Audio/Plug-Ins/HAL/MiRemote.driver"

 static var bundled: URL? {
  let url = Bundle.main.url(forResource: "MiRemote.driver", withExtension: nil)
   ?? Bundle.main.resourceURL?.appendingPathComponent("MiRemote.driver")
  guard let url, FileManager.default.fileExists(atPath: url.path) else { return nil }
  return url
 }
 static var installed: Bool { FileManager.default.fileExists(atPath: target) }

 static func install(from source: URL, done: @escaping (String) -> Void) {
  let script = """
  #!/bin/sh
  set -e
  /usr/bin/ditto \(shellQuoted(source.path)) \(shellQuoted(target))
  /usr/sbin/chown -R root:wheel \(shellQuoted(target))
  """
  runPrivileged(script, prompt: "MiRemote 需要安装虚拟音频驱动", success: "驱动已安装到 \(target)，请重启 Mac 以加载。", done: done)
 }

 static func reloadAudio(done: @escaping (String) -> Void) {
  runPrivileged("""
  #!/bin/sh
  set -e
  /usr/bin/killall coreaudiod
  """, prompt: "MiRemote 需要重载系统音频服务", success: "音频服务已重载；若仍未出现设备，请重启 Mac。", done: done)
 }

 private static func runPrivileged(_ script: String, prompt: String, success: String, done: @escaping (String) -> Void) {
  let work = FileManager.default.temporaryDirectory.appendingPathComponent("miremote-\(UUID().uuidString).sh")
  do { try script.write(to: work, atomically: true, encoding: .utf8) } catch {
   done("执行失败：\(error.localizedDescription)")
   return
  }
  let command = "/bin/sh \(shellQuoted(work.path))"
  DispatchQueue.global().async {
   let process = Process()
   process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
   process.arguments = ["-e", "do shell script \(appleQuoted(command)) with prompt \(appleQuoted(prompt)) with administrator privileges"]
   let errors = Pipe()
   process.standardError = errors
   var message = success
   do {
    try process.run()
    process.waitUntilExit()
    if process.terminationStatus != 0 {
     let text = String(data: errors.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
     message = text.contains("-128") ? "已取消。" : "执行失败：\(text.split(separator: "\n").last ?? "未知错误")"
    }
   } catch {
    message = "执行失败：\(error.localizedDescription)"
   }
   try? FileManager.default.removeItem(at: work)
   DispatchQueue.main.async { done(message) }
  }
 }

 private static func shellQuoted(_ text: String) -> String {
  "'" + text.replacingOccurrences(of: "'", with: "'\\''") + "'"
 }
 private static func appleQuoted(_ text: String) -> String {
  "\"" + text.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
 }
}
