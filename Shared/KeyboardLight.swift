import Foundation

/// Les méthodes privées de CoreBrightness dont on a besoin.
@objc private protocol BrightnessClient {
    func copyKeyboardBacklightIDs() -> [NSNumber]?
    func isKeyboardBuiltIn(_ id: UInt64) -> Bool
    func brightnessForKeyboard(_ id: UInt64) -> Float
    @objc(setBrightness:forKeyboard:) func setBrightness(_ value: Float, forKeyboard id: UInt64) -> Bool
    @objc(isAutoBrightnessEnabledForKeyboard:) func isAutoBrightnessEnabled(_ id: UInt64) -> Bool
    @objc(enableAutoBrightness:forKeyboard:) func enableAutoBrightness(_ on: Bool, forKeyboard id: UInt64) -> Bool
    @objc(suspendIdleDimming:forKeyboard:) func suspendIdleDimming(_ on: Bool, forKeyboard id: UInt64) -> Bool
}

enum LightMode: String, CaseIterable {
    case automatic, on, off
}

enum KeyboardLightError: LocalizedError {
    case unavailable, refused

    var errorDescription: String? {
        switch self {
        case .unavailable: "No backlit keyboard was found on this Mac."
        case .refused: "macOS refused to change the keyboard light."
        }
    }
}

/// L'état est relu sur le clavier à chaque fois : rien ne peut se désynchroniser.
struct KeyboardLight {
    private static let defaultLevel: Float = 0.6
    private static let levelKey = "level"

    private let client: BrightnessClient
    private let id: UInt64

    init() throws {
        let path = "/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness"
        guard dlopen(path, RTLD_NOW) != nil,
              let type = NSClassFromString("KeyboardBrightnessClient") as? NSObject.Type,
              type.instancesRespond(to: #selector(BrightnessClient.setBrightness(_:forKeyboard:)))
        else { throw KeyboardLightError.unavailable }

        client = unsafeBitCast(type.init(), to: BrightnessClient.self)
        let ids = (client.copyKeyboardBacklightIDs() ?? []).map(\.uint64Value)
        guard let id = ids.first(where: client.isKeyboardBuiltIn) ?? ids.first
        else { throw KeyboardLightError.unavailable }
        self.id = id
    }

    var level: Float { client.brightnessForKeyboard(id) }

    var mode: LightMode {
        if client.isAutoBrightnessEnabled(id) { return .automatic }
        return level > 0 ? .on : .off
    }

    /// En automatique dans une pièce claire, macOS garde un niveau infime (0,001) : invisible, donc éteint.
    var isLit: Bool { level > (mode == .automatic ? 0.01 : 0) }

    func set(_ newMode: LightMode) throws {
        let current = mode
        guard newMode != current else { return }
        if current == .on { UserDefaults.standard.set(level, forKey: Self.levelKey) }

        switch newMode {
        case .automatic:
            _ = client.suspendIdleDimming(false, forKeyboard: id)
            try check(client.enableAutoBrightness(true, forKeyboard: id))
        case .on:
            let saved = UserDefaults.standard.float(forKey: Self.levelKey)
            try setLevel(saved > 0 ? saved : Self.defaultLevel)
        case .off:
            _ = client.suspendIdleDimming(false, forKeyboard: id)
            try check(client.enableAutoBrightness(false, forKeyboard: id))
            try check(client.setBrightness(0, forKeyboard: id))
        }
    }

    /// Fixe le niveau et empêche macOS de le changer (lumière ambiante, inactivité).
    func setLevel(_ value: Float) throws {
        _ = client.suspendIdleDimming(true, forKeyboard: id)
        try check(client.enableAutoBrightness(false, forKeyboard: id))
        try check(client.setBrightness(min(max(value, 0), 1), forKeyboard: id))
    }

    private func check(_ accepted: Bool) throws {
        if !accepted { throw KeyboardLightError.refused }
    }
}
