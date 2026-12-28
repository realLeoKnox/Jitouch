import AppKit
import Combine
import SwiftUI

/// A live, local-only view of the engine boundary. No coordinates, serial IDs,
/// keycodes, app/window names, file paths or input-event contents are collected.
struct DiagnosticsPane: View {
    @ObservedObject var model: SettingsModel
    @State private var data: [AnyHashable: Any] = [:]
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private func flag(_ key: String) -> Bool? { (data[key] as? NSNumber)?.boolValue }
    private func number(_ key: String) -> String { (data[key] as? NSNumber)?.stringValue ?? "—" }
    private var devices: [[String: Any]] { data["devices"] as? [[String: Any]] ?? [] }

    private var detail: [String: Any] { data["recognitionDetails"] as? [String: Any] ?? [:] }
    private func twoFingerFrames(_ key: String) -> String {
        let counts = detail[key] as? [NSNumber] ?? []
        return counts.count > 2 ? counts[2].stringValue : "—"
    }

    var body: some View {
        Form {
            Section("Permissions") {
                status("Accessibility", flag("accessibility"))
                status("Input Monitoring", flag("inputMonitoring"))
                status("Event posting", flag("eventPosting"))
                HStack {
                    Button("Open Accessibility…") { openPrivacy("Privacy_Accessibility") }
                    Button("Open Input Monitoring…") { openPrivacy("Privacy_ListenEvent") }
                }
            }
            Section("Input sources") {
                status("Engine initialized", flag("engineRunning"))
                status("Engine settings loaded", flag("engineSettingsLoaded"))
                status("Engine global gestures", flag("engineGesturesEnabled"))
                status("Engine trackpad gestures", flag("engineTrackpadGesturesEnabled"))
                LabeledContent("Engine trackpad assignment groups", value: number("engineTrackpadAssignmentGroups"))
                status("MultitouchSupport symbols", flag("frameworkLinked"))
                status("Device ID symbol", flag("deviceIDSymbol"))
                status("Device enumeration", flag("enumeration"))
                LabeledContent("Enumerated devices", value: String(devices.count))
                ForEach(devices.indices, id: \.self) { index in
                    let device = devices[index]
                    let family = (device["family"] as? NSNumber)?.stringValue ?? "?"
                    let kind = device["kind"] as? String ?? "Unknown"
                    let result = (device["startStatus"] as? NSNumber)?.stringValue ?? "—"
                    VStack(alignment: .leading, spacing: 4) {
                        Text(jtFormat("%@ · Family %@", jt(kind), family))
                        HStack {
                            Text(jtFormat("Start status: %@", result))
                            Spacer()
                            Text(jt((device["running"] as? NSNumber)?.boolValue == true ? "Running" : "Not running"))
                        }.font(.caption).foregroundStyle(.secondary)
                    }
                }
                status("Event tap enabled", flag("eventTap"))
                LabeledContent("Event tap retries", value: number("eventTapRetries"))
            }
            Section("Live recognition") {
                LabeledContent("Trackpad frames", value: number("trackpadFrames"))
                LabeledContent("Trackpad contacts", value: number("trackpadContacts"))
                LabeledContent("Magic Mouse frames", value: number("mouseFrames"))
                LabeledContent("Magic Mouse contacts", value: number("mouseContacts"))
                LabeledContent("Pointer events", value: number("pointerEvents"))
                LabeledContent("Recognized gestures", value: number("recognizedGestures"))
                LabeledContent("Last recognized gesture", value: (data["lastGesture"] as? String).flatMap { $0.isEmpty ? nil : jt($0) } ?? "—")
                LabeledContent("Action dispatch", value: jt(data["dispatchStatus"] as? String ?? "—"))
                Text("Counters update once per second. Try a configured gesture over another application; Jitouch intentionally skips commands over its own window. Dispatch returned does not prove the target app accepted the action.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if !detail.isEmpty {
                Section("Recognition trace") {
                    LabeledContent("Raw two-contact frames", value: twoFingerFrames("rawFrames"))
                    LabeledContent("Two-contact frames after state filter", value: twoFingerFrames("afterStateFilter"))
                    LabeledContent("Two-contact frames after palm filter", value: twoFingerFrames("afterPalmFilter"))
                    LabeledContent("One-Fix last outcome", value: jt(detail["lastOneFixOutcome"] as? String ?? "none"))
                    Button("Reset recognition counters") {
                        model.engine.resetRecognitionDiagnostics()
                        refresh()
                    }
                    Text("Reset counters, then try the same gesture three times over another app and copy diagnostics. This does not reset gestures or settings.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Section {
                HStack {
                    Button("Retry input devices") { model.retryEngine(); refresh() }
                    Button("Copy diagnostics") { copyDiagnostics() }
                }
                Text("Diagnostics are local, contain no touch coordinates or keystrokes, and reset when the engine restarts.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .toolbar { ToolbarPlaceholder() }
        .onAppear(perform: refresh)
        .onReceive(ticker) { _ in refresh() }
    }

    private func refresh() { data = model.engine.diagnosticSnapshot() ?? [:] }
    private func openPrivacy(_ anchor: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
            NSWorkspace.shared.open(url)
        }
    }
    private func copyDiagnostics() {
        refresh()
        var copy = data
        copy["osVersion"] = ProcessInfo.processInfo.operatingSystemVersionString
        copy["trackpadGesturesEnabled"] = model.bool("enTPAll", default: true)
        copy["gesturesEnabled"] = model.isEnabled
        if let json = try? JSONSerialization.data(withJSONObject: copy, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: json, encoding: .utf8) {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
        }
    }
    private func status(_ title: String, _ state: Bool?) -> some View {
        LabeledContent(jt(title)) {
            Label(jt(state == true ? "Yes" : (state == false ? "No" : "Not checked")),
                  systemImage: state == true ? "checkmark.circle.fill" : (state == false ? "xmark.circle" : "questionmark.circle"))
                .foregroundStyle(state == true ? Color.green : (state == false ? Color.orange : Color.secondary))
        }
    }
}
