import SwiftUI
import Playgrounds

struct ContentView: View {
    
    @State private var permissionController =
        CameraPermissionController()
    
    var body: some View {
        VStack(spacing: 16) {
            Text("カメラ権限")
                .font(.title)

            Text(permissionController.state.title)
                .font(.headline)

            Text(permissionController.state.guidance)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            if permissionController.state == .notDetermined {
                Button("カメラの使用を許可する") {
                    Task {
                        await permissionController.prepareCameraAccess()
                    }
                }
                .buttonStyle(.borderedProminent)
            }

            if permissionController.state == .requesting {
                ProgressView()
            }
        }
        .padding()
        .task {
            await permissionController.prepareCameraAccess()
        }
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
