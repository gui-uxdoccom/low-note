// Decides when to show the low battery notification.
// Pure logic with no system calls, so it can be unit tested.

struct LowBatteryAlert {
    /// Notify when the battery is at or below this percentage.
    let threshold: Int

    /// True while the next low reading should trigger a notification.
    private(set) var armed = true

    init(threshold: Int = 10) {
        self.threshold = threshold
    }

    /// Call with every reading. Returns true when a notification should be
    /// shown: once each time the battery falls to the threshold while not
    /// charging. It will not fire again until the speaker has been charging
    /// or has risen back above the threshold.
    mutating func shouldNotify(for reading: BatteryReading) -> Bool {
        if reading.charging || reading.percent > threshold {
            armed = true
            return false
        }
        guard armed else { return false }
        armed = false
        return true
    }
}
