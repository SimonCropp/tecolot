import CoreGraphics
import Foundation

// The windows on screen of the app named, front first.
let owner = CommandLine.arguments[1]
let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
var found = 0
for window in list {
    guard window[kCGWindowOwnerName as String] as? String == owner, window[kCGWindowLayer as String] as? Int == 0 else {
        continue
    }
    found += 1
    let title = window[kCGWindowName as String] as? String ?? "(title not given)"
    let bounds = window[kCGWindowBounds as String] as? [String: Any] ?? [:]
    print("  \(title) \(bounds["Width"] ?? "")x\(bounds["Height"] ?? "") at \(bounds["X"] ?? ""),\(bounds["Y"] ?? "")")
}
print("  \(found) on screen")
