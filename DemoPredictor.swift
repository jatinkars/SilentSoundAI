import Foundation
import Combine

final class DemoPredictor: ObservableObject {
    @Published var label: String = "—"
    @Published var confidence: Float = 0.0
    @Published var latencyMs: Double = 0

    private var timer: Timer?
    private var index = 0

    // Scripted demo sentence: "I NEED HELP"
    private let stream: [(String, Float)] = [
        ("I", 0.92), ("I", 0.94), ("I", 0.93),
        ("space", 0.88),
        ("N", 0.86), ("E", 0.89), ("E", 0.91), ("D", 0.87),
        ("space", 0.88),
        ("H", 0.90), ("E", 0.91), ("L", 0.89), ("P", 0.90),
        ("nothing", 0.60), ("nothing", 0.60)
    ]

    func start() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in
            guard let self else { return }
            let start = Date()
            let item = self.stream[self.index % self.stream.count]
            self.index += 1

            self.label = item.0
            self.confidence = item.1
            self.latencyMs = Date().timeIntervalSince(start) * 1000.0 + Double.random(in: 4...12)
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }
}
