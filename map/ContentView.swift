import Playgrounds
import SwiftUI

struct ContentView: View {
#if os(iOS)
    @State private var isShowingARTracking = false
#endif

    var body: some View {
#if os(iOS)
        homeContent
            .fullScreenCover(isPresented: $isShowingARTracking) {
                ARTrackingView()
            }
#else
        homeContent
#endif
    }

    private var homeContent: some View {
        VStack(spacing: 24) {
            Image(systemName: "arkit")
                .font(.system(size: 64))
                .foregroundStyle(.tint)

            VStack(spacing: 8) {
                Text("VPS Map")
                    .font(.largeTitle.bold())

                Text("カメラ映像から端末の位置と向きを推定します。")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }

#if os(iOS)
            Button("AR Trackingを開始") {
                isShowingARTracking = true
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Label(
                "開始するとカメラを使用します",
                systemImage: "camera.fill"
            )
            .font(.footnote)
            .foregroundStyle(.secondary)
#else
            ContentUnavailableView(
                "AR Tracking非対応",
                systemImage: "camera.fill",
                description: Text("Phase 1のAR TrackingはiPhoneまたはiPadで利用できます。")
            )
#endif
        }
        .frame(maxWidth: 420)
        .padding(32)
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
