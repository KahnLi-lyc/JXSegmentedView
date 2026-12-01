import UIKit

@main
@MainActor
final class AppDelegate: UIResponder, UIApplicationDelegate {}

@MainActor
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let arguments = ProcessInfo.processInfo.arguments
        UIView.appearance().semanticContentAttribute = arguments.contains("--rtl") ? .forceRightToLeft : .forceLeftToRight
        let window = UIWindow(windowScene: windowScene)
        if arguments.contains("--dark") { window.overrideUserInterfaceStyle = .dark }
        if arguments.contains("--light") { window.overrideUserInterfaceStyle = .light }
        window.rootViewController = UINavigationController(rootViewController: GlassViewController())
        window.tintColor = .systemIndigo
        window.makeKeyAndVisible()
        self.window = window
    }
}
