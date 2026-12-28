import SwiftUI
import WidgetKit

@main
struct KeyLightApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        Window("KeyLight", id: "main") { ContentView() }
            .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

struct ContentView: View {
    @State private var mode = LightMode.automatic
    @State private var level: Float = 0
    @State private var problem: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Keyboard light", selection: Binding(get: { mode }, set: { choose($0) })) {
                Text("Automatic").tag(LightMode.automatic)
                Text("Stays on").tag(LightMode.on)
                Text("Stays off").tag(LightMode.off)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            Slider(value: Binding(get: { level }, set: { dim($0) }), in: 0...1) {
                Text("Brightness")
            } minimumValueLabel: {
                Image(systemName: "light.min")
            } maximumValueLabel: {
                Image(systemName: "light.max")
            }

            if let problem {
                Label(problem, systemImage: "exclamationmark.triangle").foregroundStyle(.red)
            }

            Divider()

            Text("Add it to Control Center").font(.headline)
            Text("""
            1. Open Control Center and click Edit Controls.
            2. Search for KeyLight, then add Keyboard Light.
            3. For a slider, add Apple's own Keyboard Brightness.
            """)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: 400)
        .task {
            // Le clavier peut changer d'état ailleurs (touches, Centre de contrôle).
            while !Task.isCancelled {
                refresh()
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func choose(_ newMode: LightMode) {
        attempt { try $0.set(newMode) }
    }

    private func dim(_ value: Float) {
        level = value
        attempt { try $0.setLevel(value) }
    }

    private func attempt(_ change: (KeyboardLight) throws -> Void) {
        do {
            let light = try KeyboardLight()
            try change(light)
            mode = light.mode
            problem = nil
            ControlCenter.shared.reloadAllControls()
        } catch {
            problem = error.localizedDescription
        }
    }

    private func refresh() {
        do {
            let light = try KeyboardLight()
            mode = light.mode
            level = light.level
        } catch {
            problem = error.localizedDescription
        }
    }
}
