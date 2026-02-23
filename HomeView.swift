import SwiftUI

struct HomeView: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, .blue.opacity(0.55)],
                           startPoint: .top,
                           endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer()

                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(.white)

                Text("SilentSoundAI")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.white)

                Text("Real-time sign to text, on device.\nPrivate. Fast. Made for accessibility.")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)

                VStack(spacing: 10) {
                    NavigationLink {
                        LiveTranslateView()
                    } label: {
                        Label("Start Translating", systemImage: "camera.viewfinder")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 18))
                    }
                    .foregroundStyle(.white)

                    NavigationLink {
                        HowItWorksView()
                    } label: {
                        Label("How it works", systemImage: "info.circle")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
                    }
                    .foregroundStyle(.white.opacity(0.95))
                }
                .padding(.horizontal, 22)

                Spacer()

                Text(simulatorNote)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.bottom, 18)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var simulatorNote: String {
        #if targetEnvironment(simulator)
        return "Running in Simulator: Demo Mode is enabled."
        #else
        return "Tip: Use good lighting and hold signs steady."
        #endif
    }
}
