import AVFoundation

final class SpeechService {
    private let synth = AVSpeechSynthesizer()

    func speak(_ text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        let u = AVSpeechUtterance(string: clean)
        u.voice = AVSpeechSynthesisVoice(language: "en-US")
        u.rate = 0.48
        synth.stopSpeaking(at: .immediate)
        synth.speak(u)
    }
}
