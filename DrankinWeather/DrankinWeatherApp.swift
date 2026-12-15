import SwiftUI

@main
struct DrankinWeatherApp: App {
    @State private var appModel = AppModel.preview

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appModel)
                .preferredColorScheme(.light)
        }
    }
}
