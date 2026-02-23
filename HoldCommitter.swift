import Foundation

final class HoldCommitter {
    private var current: String = "nothing"
    private var holdStart: TimeInterval = 0
    private var lastCommitted: String = "nothing"
    private var lastCommitTime: TimeInterval = 0

    var holdSeconds: TimeInterval = 0.45
    var cooldownSeconds: TimeInterval = 0.35

    func update(label: String, now: TimeInterval) -> String? {
        if label != current {
            current = label
            holdStart = now
            return nil
        }

        let heldLongEnough = (now - holdStart) >= holdSeconds
        let cooldownPassed = (now - lastCommitTime) >= cooldownSeconds
        let notSameAsLast = label != lastCommitted

        guard heldLongEnough, cooldownPassed, notSameAsLast else { return nil }

        lastCommitted = label
        lastCommitTime = now
        return label
    }

    func reset() {
        current = "nothing"
        holdStart = 0
        lastCommitted = "nothing"
        lastCommitTime = 0
    }
}
