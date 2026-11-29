// The parts of JBL's Bluetooth LE protocol this app relies on.
// Pure data handling with no Bluetooth calls, so it can be unit tested.
//
// Source: community reverse engineering of the JBL Portable app (see README),
// confirmed on a JBL Go 4. JBL does not document any of this.

import Foundation

struct BatteryReading: Equatable {
    let percent: Int
    let charging: Bool
}

enum JBLProtocol {
    /// JBL's GATT service and its two characteristics.
    static let serviceUUID = "65786365-6C70-6F69-6E74-2E636F6D0000"
    static let notifyUUID  = "65786365-6C70-6F69-6E74-2E636F6D0001"
    static let writeUUID   = "65786365-6C70-6F69-6E74-2E636F6D0002"

    /// "Send me device-info token 0x44 (battery)".
    static let batteryRequest: [UInt8] = [0xAA, 0x13, 0x02, 0x00, 0x44]

    /// Product IDs as they appear in the advertisement (little-endian bytes).
    /// Only models listed here are picked up. Add a model only after it has
    /// been confirmed on real hardware.
    static let knownProducts: [[UInt8]: String] = [
        [0xe4, 0x20]: "JBL Go 4",
    ]

    /// Returns the model name if the advertisement's manufacturer data comes
    /// from a supported speaker. Layout: 57 00 (Harman) | product ID (2) | ...
    static func product(fromManufacturerData data: Data) -> String? {
        let b = [UInt8](data)
        guard b.count >= 4, b[0] == 0x57, b[1] == 0x00 else { return nil }
        return knownProducts[[b[2], b[3]]]
    }

    /// Parses a notification of the form
    ///   AA 12 <len> <device index> 44 <value>
    /// where value bit 7 = charging and bits 0-6 = percent.
    /// Returns nil for any other notification.
    static func batteryReading(fromNotification data: Data) -> BatteryReading? {
        let b = [UInt8](data)
        guard b.count >= 6, b[0] == 0xAA, b[1] == 0x12 else { return nil }
        let length = Int(b[2])
        guard length >= 3, b.count >= 3 + length, b[4] == 0x44 else { return nil }
        let value = b[5]
        return BatteryReading(percent: min(Int(value & 0x7f), 100), charging: value & 0x80 != 0)
    }
}

/// How full the menu bar gauge should be for a battery level: 0.0 to 1.0, or
/// nil when the level is unknown. Out-of-range levels are clamped.
func gaugeFraction(forLevel level: Int?) -> Double? {
    guard let level else { return nil }
    return Double(min(max(level, 0), 100)) / 100
}
