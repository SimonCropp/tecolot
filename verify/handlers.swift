import AppKit

// What opens a folder, by default and at all, as macOS has it.
let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
print("default: \(NSWorkspace.shared.urlForApplication(toOpen: folder)?.path ?? "none")")
for app in NSWorkspace.shared.urlsForApplications(toOpen: folder) {
    print("  \(app.path)")
}
