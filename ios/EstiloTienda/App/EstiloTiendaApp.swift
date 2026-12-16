import SwiftUI
import UIKit

// @main es el punto de entrada, equivalente al main de Java.
@main
struct EstiloTiendaApp: App {

    // @State mantiene viva una sola instancia del estado durante la vida de la app.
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
                // Las vistas hijas leen esta instancia mediante @Environment(AppState.self).
                .environment(app)
                .preferredColorScheme(.light)
                .tint(Tema.terracota)
                .task {
                    // .task ejecuta trabajo async al aparecer la escena.
                    await app.restaurarSesion()
                }
        }
    }
}
