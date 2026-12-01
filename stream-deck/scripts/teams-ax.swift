// Control Microsoft Teams (new Teams / MSTeams) meeting buttons via the Accessibility API.
// Compiled on first use by teams-ax.sh.
// Usage: teams-ax toggle-mute | mute | unmute | camera | raise | leave | start-share | stop-share | react <label> | react-probe | dump | warm
import AppKit
import ApplicationServices

let buttonRoles: Set<String> = ["AXButton", "AXMenuButton", "AXCheckBox", "AXMenuItem", "AXPopUpButton"]
let fetchAttrs = ["AXRole", "AXTitle", "AXDescription", "AXChildren"] as CFArray

struct Node {
    let element: AXUIElement
    let role: String
    let label: String
    let children: [AXUIElement]
}

func fail(_ msg: String) -> Never {
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!)
    exit(1)
}

// One IPC round trip per element instead of one per attribute.
func node(_ e: AXUIElement) -> Node? {
    var values: CFArray?
    guard AXUIElementCopyMultipleAttributeValues(e, fetchAttrs, [], &values) == .success,
          let vals = values as? [AnyObject], vals.count == 4 else { return nil }
    let role = vals[0] as? String ?? ""
    let title = vals[1] as? String ?? ""
    let desc = vals[2] as? String ?? ""
    let children = vals[3] as? [AXUIElement] ?? []
    return Node(element: e, role: role, label: title.isEmpty ? desc : title, children: children)
}

func teamsApp() -> AXUIElement {
    guard AXIsProcessTrusted() else {
        fail("This process is not trusted for Accessibility (System Settings → Privacy & Security → Accessibility)")
    }
    guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: "com.microsoft.teams2").first else {
        fail("MSTeams not running")
    }
    let ax = AXUIElementCreateApplication(app.processIdentifier)
    AXUIElementSetMessagingTimeout(ax, 2.0)
    AXUIElementSetAttributeValue(ax, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
    return ax
}

// AXWindows can omit floating panels (e.g. the sharing toolbar), so also include the app's direct children.
func windows(_ app: AXUIElement) -> [AXUIElement] {
    var result: [AXUIElement] = []
    for attr in [kAXWindowsAttribute, kAXChildrenAttribute] {
        var v: AnyObject?
        guard AXUIElementCopyAttributeValue(app, attr as CFString, &v) == .success else { continue }
        for e in v as? [AXUIElement] ?? [] where !result.contains(where: { CFEqual($0, e) }) {
            result.append(e)
        }
    }
    return result
}

// Depth-first; visits later children first because the meeting toolbar sits near the end of the tree.
func walk(_ root: AXUIElement, _ visit: (Node) -> Bool) {
    var stack = [root]
    while let e = stack.popLast() {
        guard let n = node(e) else { continue }
        if visit(n) { return }
        stack.append(contentsOf: n.children)
    }
}

// Searches visible windows before minimised ones: while sharing, the minimised full meeting window still
// exposes its buttons, but presses on it are ignored, so a match there must not shadow the compact view's.
func find(_ app: AXUIElement, _ labels: [String]) -> (node: Node, window: AXUIElement)? {
    let all = windows(app)
    let ordered = all.filter { !isMinimized($0) } + all.filter(isMinimized)
    for w in ordered {
        var found: Node?
        walk(w) { n in
            if buttonRoles.contains(n.role), labels.contains(where: { n.label.hasPrefix($0) }) {
                found = n
                return true
            }
            return false
        }
        if let found { return (found, w) }
    }
    return nil
}

func isMinimized(_ w: AXUIElement) -> Bool {
    var v: AnyObject?
    AXUIElementCopyAttributeValue(w, kAXMinimizedAttribute as CFString, &v)
    return v as? Bool ?? false
}

// While screen sharing, Teams minimises the full meeting window and moves to a compact view that lacks
// Leave and React; presses on the minimised window are ignored. Restore it (and leave it restored) first.
func withRestoredWindow(_ app: AXUIElement, containing labels: [String], _ body: () -> Void) {
    guard let w = find(app, labels)?.window, isMinimized(w) else { return body() }
    AXUIElementSetAttributeValue(w, kAXMinimizedAttribute as CFString, kCFBooleanFalse)
    Thread.sleep(forTimeInterval: 0.5)
    body()
}

func press(_ app: AXUIElement, _ labels: [String]) -> String {
    guard let n = find(app, labels)?.node else { fail("Button not found: \(labels.joined(separator: " / "))") }
    let err = AXUIElementPerformAction(n.element, kAXPressAction as CFString)
    guard err == .success else { fail("Press failed on \(n.label): \(err.rawValue)") }
    return "Pressed: \(n.label)"
}

func log(_ msg: String) {
    FileHandle.standardError.write(("[close-flyout] " + msg + "\n").data(using: .utf8)!)
}

func parent(_ e: AXUIElement) -> AXUIElement? {
    var v: AnyObject?
    guard AXUIElementCopyAttributeValue(e, kAXParentAttribute as CFString, &v) == .success else { return nil }
    return (v as! AXUIElement)
}

func actions(_ e: AXUIElement) -> [String] {
    var names: CFArray?
    guard AXUIElementCopyActionNames(e, &names) == .success else { return [] }
    return names as? [String] ?? []
}

// The compact (sharing) view closes the reactions flyout after an item is picked; the full meeting view
// leaves it open, which traps focus and breaks later presses. `sentinel` is a label that only shows while
// the flyout is open. Each strategy below is tried in turn until the sentinel disappears.
func closeReactionsFlyout(_ app: AXUIElement, sentinel: String) {
    func isOpen() -> Bool {
        Thread.sleep(forTimeInterval: 0.3)
        return find(app, [sentinel]) != nil
    }
    guard isOpen() else { return log("closed by itself (or '\(sentinel)' not visible)") }

    // 1. AXCancel on the flyout: walk up from the sentinel button to whichever ancestor supports it.
    var e = find(app, [sentinel])?.node.element
    for depth in 0..<12 {
        guard let cur = e else { break }
        if actions(cur).contains(kAXCancelAction),
           AXUIElementPerformAction(cur, kAXCancelAction as CFString) == .success {
            log("AXCancel on ancestor \(depth)")
            if !isOpen() { return log("closed via AXCancel") }
        }
        e = parent(cur)
    }

    // 2. Press React again; in the older UI it toggled the flyout.
    if find(app, ["React"]) != nil {
        _ = press(app, ["React"])
        if !isOpen() { return log("closed via React toggle") }
    }

    // 3. Escape. Electron ignores key events posted to a background process, so bring Teams forward and
    //    send it through the HID tap, which is what a real key press goes through.
    guard let teams = NSRunningApplication.runningApplications(withBundleIdentifier: "com.microsoft.teams2").first else { return }
    teams.activate()
    Thread.sleep(forTimeInterval: 0.2)
    let escape: CGKeyCode = 53
    for down in [true, false] {
        CGEvent(keyboardEventSource: nil, virtualKey: escape, keyDown: down)?.post(tap: .cghidEventTap)
    }
    if !isOpen() { return log("closed via Escape") }
    log("still open after all strategies")
}

func dumpButtons(_ app: AXUIElement) {
    for w in windows(app) {
        let n = node(w)
        print("=== \(n?.role ?? "?"): \(n?.label ?? "?") (minimized: \(isMinimized(w)))")
        walk(w) { n in
            if buttonRoles.contains(n.role) { print("[\(n.role)] \(n.label)") }
            return false
        }
    }
}

let args = CommandLine.arguments.dropFirst()
guard let cmd = args.first else {
    fail("Usage: teams-ax toggle-mute | mute | unmute | camera | raise | leave | start-share | stop-share | react <label> | react-probe | dump | warm")
}
let app = teamsApp()

switch cmd {
case "toggle-mute": print(press(app, ["Mute mic", "Unmute mic"]))
case "mute":
    if find(app, ["Unmute mic"]) != nil { print("Already muted") } else { print(press(app, ["Mute mic"])) }
case "unmute":
    if find(app, ["Mute mic"]) != nil { print("Already unmuted") } else { print(press(app, ["Unmute mic"])) }
case "camera": print(press(app, ["Turn camera on", "Turn camera off"]))
case "raise":
    // The compact (sharing) view has its own Raise/Lower button; the full view now keeps it in the reactions flyout.
    let handLabels = ["Raise", "Lower"]
    if let n = find(app, handLabels), !isMinimized(n.window) {
        print(press(app, handLabels))
    } else {
        withRestoredWindow(app, containing: ["React"]) {
            print(press(app, ["React"]))
            Thread.sleep(forTimeInterval: 0.7)
            print(press(app, handLabels))
            // The hand button's label flips once pressed, so watch a reaction to tell whether the flyout is open.
            closeReactionsFlyout(app, sentinel: "Like")
        }
    }
case "leave": withRestoredWindow(app, containing: ["Leave"]) { print(press(app, ["Leave"])) }
case "start-share": print(press(app, ["Share"]))
case "stop-share": print(press(app, ["Stop sharing", "Stop presenting"]))
case "dump": dumpButtons(app)
case "warm":
    // Walk every window fully so Teams builds its accessibility tree; prints the node count.
    var count = 0
    for w in windows(app) { walk(w) { _ in count += 1; return false } }
    print(count)
case "react-probe":
    print(press(app, ["React"]))
    Thread.sleep(forTimeInterval: 0.7)
    dumpButtons(app)
case "react":
    guard args.count >= 2 else { fail("Usage: teams-ax react <label>") }
    withRestoredWindow(app, containing: ["React"]) {
        print(press(app, ["React"]))
        Thread.sleep(forTimeInterval: 0.7)
        let reaction = args[args.startIndex + 1]
        print(press(app, [reaction]))
        closeReactionsFlyout(app, sentinel: reaction)
    }
default: fail("Unknown command: \(cmd)")
}
