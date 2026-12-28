import AppIntents
import SwiftUI
import WidgetKit

struct ToggleLightIntent: SetValueIntent {
    static let title: LocalizedStringResource = "Keyboard Light"
    static let isDiscoverable = false
    @Parameter(title: "On") var value: Bool

    func perform() async throws -> some IntentResult {
        try KeyboardLight().set(value ? .on : .off)
        return .result()
    }
}

struct LightProvider: ControlValueProvider {
    var previewValue: Bool { true }
    func currentValue() async throws -> Bool { try KeyboardLight().isLit }
}

struct LightControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "fr.sacha.keylight.light", provider: LightProvider()) { isOn in
            ControlWidgetToggle("Keyboard Light", isOn: isOn, action: ToggleLightIntent()) { isOn in
                Label(isOn ? "On" : "Off", systemImage: isOn ? "light.max" : "light.min")
            }
            .tint(.yellow)
        }
        .displayName("Keyboard Light")
        .description("Turns the keyboard light on or off, and keeps it that way.")
    }
}

@main
struct KeyLightControls: WidgetBundle {
    var body: some Widget {
        LightControl()
    }
}
