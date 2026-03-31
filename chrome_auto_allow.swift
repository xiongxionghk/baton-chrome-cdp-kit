import Cocoa
import ApplicationServices

let logPath = NSHomeDirectory() + "/Library/Logs/chrome-auto-allow.log"

func log(_ msg: String) {
    let ts = ISO8601DateFormatter().string(from: Date())
    let line = "\(ts) \(msg)\n"
    if let handle = FileHandle(forWritingAtPath: logPath) {
        handle.seekToEndOfFile()
        handle.write(line.data(using: .utf8)!)
        handle.closeFile()
    } else {
        FileManager.default.createFile(atPath: logPath, contents: line.data(using: .utf8))
    }
}

func findAndClickAllow(_ elem: AXUIElement, _ depth: Int) -> Bool {
    if depth > 15 { return false }
    
    var role: AnyObject?
    AXUIElementCopyAttributeValue(elem, kAXRoleAttribute as CFString, &role)
    let r = (role as? String) ?? ""
    
    if r == "AXWebArea" { return false }
    
    if r == "AXButton" {
        var desc: AnyObject?
        AXUIElementCopyAttributeValue(elem, kAXDescriptionAttribute as CFString, &desc)
        if let d = desc as? String, d == "允许" {
            let err = AXUIElementPerformAction(elem, kAXPressAction as CFString)
            return err == .success
        }
    }
    
    var children: AnyObject?
    AXUIElementCopyAttributeValue(elem, kAXChildrenAttribute as CFString, &children)
    if let kids = children as? [AXUIElement] {
        for kid in kids {
            if findAndClickAllow(kid, depth + 1) { return true }
        }
    }
    return false
}

class Checker {
    var timer: Timer?
    
    func start() {
        let trusted = AXIsProcessTrustedWithOptions(
            [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        )
        if !trusted {
            log("ERROR: 没有辅助功能权限")
            exit(1)
        }
        
        log("Started (PID \(ProcessInfo.processInfo.processIdentifier))")
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.check()
        }
    }
    
    func check() {
        let apps = NSWorkspace.shared.runningApplications
        guard let chrome = apps.first(where: { $0.localizedName == "Google Chrome" }) else { return }
        
        let chromeApp = AXUIElementCreateApplication(chrome.processIdentifier)
        var windows: AnyObject?
        AXUIElementCopyAttributeValue(chromeApp, kAXWindowsAttribute as CFString, &windows)
        guard let wins = windows as? [AXUIElement] else { return }
        
        for w in wins {
            var children: AnyObject?
            AXUIElementCopyAttributeValue(w, kAXChildrenAttribute as CFString, &children)
            guard let kids = children as? [AXUIElement] else { continue }
            
            for kid in kids {
                var role: AnyObject?
                AXUIElementCopyAttributeValue(kid, kAXRoleAttribute as CFString, &role)
                var sub: AnyObject?
                AXUIElementCopyAttributeValue(kid, kAXSubroleAttribute as CFString, &sub)
                var title: AnyObject?
                AXUIElementCopyAttributeValue(kid, kAXTitleAttribute as CFString, &title)
                
                let r = (role as? String) ?? ""
                let s = (sub as? String) ?? ""
                let t = (title as? String) ?? ""
                
                // 匹配 AXSheet 或 AXApplicationAlertDialog
                let isDialog = (r == "AXSheet" || s == "AXApplicationAlertDialog")
                let isTarget = (t.contains("远程调试") || t.contains("要允许"))
                
                if isDialog && isTarget {
                    if findAndClickAllow(kid, 0) {
                        log("✅ 已自动点击「允许」")
                    }
                }
            }
        }
    }
}

let app = NSApplication.shared
let checker = Checker()
checker.start()
app.run()
