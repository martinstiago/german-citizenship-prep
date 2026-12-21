import HotwireNative
import SwiftUI
import UIKit

@main
struct EinbuergerungstestApp: App {
    init() {
        configureHotwire()
    }

    var body: some Scene {
        WindowGroup {
            TabsView()
                .ignoresSafeArea()
        }
    }
}

/// The server the app shows: `HotwireBaseURL` from Info.plist, `http://localhost:3000` if it is missing.
enum Server {
    static let baseURL: URL = {
        let value = Bundle.main.object(forInfoDictionaryKey: "HotwireBaseURL") as? String
        return URL(string: value ?? "") ?? URL(string: "http://localhost:3000")!
    }()
}

private func configureHotwire() {
    // Bundled copy of public/configurations/ios_v1.json (works offline), refreshed from the server.
    var sources: [PathConfiguration.Source] = []
    if let bundled = Bundle.main.url(forResource: "path-configuration", withExtension: "json") {
        sources.append(.file(bundled))
    }
    sources.append(.server(Server.baseURL.appendingPathComponent("configurations/ios_v1.json")))
    Hotwire.loadPathConfiguration(from: sources)

    // The Rails app recognizes the shell by this prefix (plus the "Hotwire Native iOS" part Hotwire adds).
    // An iPad web view pretends to be a Mac, so say so: the iPad's tab bar floats over the top of the page and
    // Rails makes room for it (`native_ipad_app?`).
    let isPad = UIDevice.current.userInterfaceIdiom == .pad
    Hotwire.config.applicationUserAgentPrefix = isPad ? "Einbuergerungstest; iPad;" : "Einbuergerungstest;"
    Hotwire.config.backButtonDisplayMode = .minimal
    #if DEBUG
    Hotwire.config.debugLoggingEnabled = true
    #endif
}

/// Hosts Hotwire Native's tab bar controller: each tab is its own navigation stack of web pages.
struct TabsView: UIViewControllerRepresentable {
    func makeCoordinator() -> NavigatorHandler { NavigatorHandler() }

    func makeUIViewController(context: Context) -> HotwireTabBarController {
        let controller = HotwireTabBarController(navigatorDelegate: context.coordinator, lazyLoadTabs: true)
        controller.load(HotwireTab.all)
        return controller
    }

    func updateUIViewController(_ controller: HotwireTabBarController, context: Context) {}
}

/// Default navigation: every visit is accepted and shown as a web page.
final class NavigatorHandler: NSObject, NavigatorDelegate {}

extension HotwireTab {
    static var all: [HotwireTab] {
        let titles = TabTitles.current
        return [
            HotwireTab(title: titles[0], image: UIImage(systemName: "house")!, url: Server.baseURL),
            HotwireTab(title: titles[1], image: UIImage(systemName: "list.bullet")!, url: Server.baseURL.appendingPathComponent("questions")),
            HotwireTab(title: titles[2], image: UIImage(systemName: "checkmark")!, url: Server.baseURL.appendingPathComponent("mock_test/new")),
        ]
    }
}
