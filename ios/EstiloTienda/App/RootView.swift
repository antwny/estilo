import SwiftUI

struct RootView: View {

    @Environment(AppState.self) private var app

    var body: some View {
        @Bindable var estado = app

        ZStack {
            if app.cargandoSesion {
                PantallaSplash()
                    .transition(.opacity)
            } else {
                TabView(selection: $estado.tab) {
                    InicioView()
                        .tabItem { Label("Inicio", systemImage: "house") }
                        .tag(TabPrincipal.inicio)

                    BuscarView()
                        .tabItem { Label("Buscar", systemImage: "magnifyingglass") }
                        .tag(TabPrincipal.buscar)

                    if app.esAdmin {
                        AdminPanelView()
                            .tabItem { Label("Panel", systemImage: "chart.bar.xaxis") }
                            .tag(TabPrincipal.admin)
                    } else {
                        FavoritosView()
                            .tabItem { Label("Favoritos", systemImage: "heart") }
                            .tag(TabPrincipal.favoritos)
                    }

                    CarritoView()
                        .tabItem { Label("Carrito", systemImage: "bag") }
                        .tag(TabPrincipal.carrito)
                        .badge(app.carritoCantidad)

                    PerfilView()
                        .tabItem { Label("Perfil", systemImage: "person") }
                        .tag(TabPrincipal.perfil)
                }
                .tint(Tema.terracota)
                .transition(.opacity)
                .onChange(of: estado.tab) { _, _ in
                    if estado.compraCompletada {
                        estado.compraCompletada = false
                        estado.mostrarCheckout = false
                    }
                }
                .onChange(of: estado.esAdmin) { _, esAdmin in
                    if esAdmin && estado.tab == .favoritos {
                        estado.tab = .admin
                    } else if !esAdmin && estado.tab == .admin {
                        estado.tab = .favoritos
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: app.cargandoSesion)
        .sheet(isPresented: $estado.mostrarAuth) {
            AuthView(modoInicial: app.modoAuth)
                .environment(app)
        }
    }
}

struct PantallaSplash: View {
    var body: some View {
        ZStack {
            Tema.crema.ignoresSafeArea()

            VStack(spacing: 18) {
                Text("ET")
                    .font(Tema.tituloFuerte(46))
                    .foregroundStyle(Tema.crema)
                    .frame(width: 104, height: 104)
                    .background(Tema.tinta, in: RoundedRectangle(cornerRadius: 28, style: .continuous))

                VStack(spacing: 5) {
                    Text("Estilo Tienda")
                        .font(Tema.titulo(30))
                        .foregroundStyle(Tema.tinta)
                    Text("Ropa con identidad")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                        .tracking(1.6)
                        .textCase(.uppercase)
                }

                ProgressView()
                    .tint(Tema.terracota)
                    .padding(.top, 14)
            }
        }
    }
}
