import AppKit
import SwiftUI

/// Reuses Jitouch's original hand/finger animation data, not the recognizer.
/// The preview is illustrative and never posts events or changes assignments.
struct GestureAnimationPreview: View {
    let gesture: String
    let kind: DeviceKind
    let handed: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var playing = true

    private var known: Bool {
        kind.gestureCatalog.contains(gesture) && gesture != "All Unassigned Gestures"
    }

    private var mirror: Bool {
        // The edge-volume gestures refer to the physical edge, not handedness.
        handed && kind != .drawing && !gesture.contains("Volume Scrub")
    }

    var body: some View {
        if known {
            VStack(alignment: .center, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: kind == .magicMouse ? 24 : 12)
                        .fill(Color(nsColor: .controlBackgroundColor))
                    RoundedRectangle(cornerRadius: kind == .magicMouse ? 24 : 12)
                        .strokeBorder(Color.secondary.opacity(0.35), lineWidth: 1)
                    LegacyGestureAnimation(gesture: gesture, device: kind == .magicMouse ? 1 : 0,
                                           handed: mirror, playing: playing && !reduceMotion)
                        .accessibilityHidden(true)
                }
                .frame(width: kind == .magicMouse ? 90 : 190, height: 116)
                HStack {
                    if reduceMotion {
                        Text("Static preview (Reduce Motion)")
                            .font(.caption)
                    } else {
                        Button {
                            playing.toggle()
                        } label: {
                            Label(playing ? LocalizedStringKey("Pause preview") : LocalizedStringKey("Play preview"),
                                  systemImage: playing ? "pause.fill" : "play.fill")
                        }
                        .buttonStyle(.borderless)
                    }
                    Text("Schematic only — no input events are sent.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .onChange(of: gesture) { _ in playing = true }
        } else {
            Text("No specific preview for this gesture.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct LegacyGestureAnimation: NSViewRepresentable {
    let gesture: String
    let device: Int32
    let handed: Bool
    let playing: Bool

    func makeNSView(context: Context) -> GesturePreviewView {
        let view: GesturePreviewView = GesturePreviewView(device: device)
        view.handed = handed ? 1 : 0
        view.create(gesture, device: device)
        if playing { view.startTimer() } else { view.showStaticFrame() }
        return view
    }

    func updateNSView(_ view: GesturePreviewView, context: Context) {
        if view.ges != gesture || view.handed != (handed ? 1 : 0) {
            view.handed = handed ? 1 : 0
            view.create(gesture, device: device)
        }
        if playing { view.startTimer() } else { view.showStaticFrame() }
    }

    static func dismantleNSView(_ view: GesturePreviewView, coordinator: ()) {
        view.stopTimer()
    }
}
