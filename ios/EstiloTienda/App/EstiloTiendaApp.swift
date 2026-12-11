import SwiftUI
import UIKit

@main
struct EstiloTiendaApp: App {

    @State private var app = AppState()

    init() {
        let tabBar = UITabBarAppearance()
        tabBar.configureWithOpaqueBackground()
        tabBar.backgroundColor = UIColor(Tema.crema)
        tabBar.shadowColor = UIColor(Tema.borde)
        UITabBar.appearance().standardAppearance = tabBar
        UITabBar.appearance().scrollEdgeAppearance = tabBar

        let navBar = UINavigationBarAppearance()
        navBar.configureWithOpaqueBackground()
        navBar.backgroundColor = UIColor(Tema.crema)
        navBar.shadowColor = .clear
        navBar.titleTextAttributes = [
            .foregroundColor: UIColor(Tema.tinta),
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]
        navBar.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Tema.tinta),
            .font: UIFont.systemFont(ofSize: 34, weight: .regular)
        ]
        UINavigationBar.appearance().standardAppearance = navBar
        UINavigationBar.appearance().scrollEdgeAppearance = navBar
        UINavigationBar.appearance().compactAppearance = navBar
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .preferredColorScheme(.light)
                .tint(Tema.terracota)
                .task {
                    await app.restaurarSesion()
                }
        }
    }
}
