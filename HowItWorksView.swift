import SwiftUI

struct HowItWorksView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("How SilentSoundAI works")
                    .font(.title2.bold())

                Group {
                    Text("1) The camera captures frames using AVFoundation.")
                    Text("2) On-device ML predicts the sign label.")
                    Text("3) A stabiliser reduces flicker and commits letters into a sentence.")
                    Text("4) Smart Compose suggests next words offline.")
                }

                Divider().padding(.vertical, 6)

                Text("Demo Mode")
                    .font(.headline)

                Text("Swift Student Challenge app playgrounds run in the iOS Simulator. The Simulator has no live camera, so SilentSoundAI automatically runs a demo prediction stream so the experience works end to end.")

                Divider().padding(.vertical, 6)

                Text("Privacy")
                    .font(.headline)

                Text("All processing stays on device. No frames are uploaded.")
            }
            .padding()
        }
        .navigationTitle("About")
    }
}
