import SwiftUI
import Combine

class AppRouter: ObservableObject {
    enum Route: Hashable, Equatable {
        case home
        case collection(String)
        case product(String)
        case search
        case cart
        case favorites
        case profile
    }
    
    @Published var currentRoute: Route = .home
    @Published var navPath = NavigationPath()
    
    func navigateTo(_ route: Route) {
        //currentRoute = route
        //navPath.append(route)
        
        switch route {
                case .home, .search, .cart, .favorites, .profile:
                    // Change the selected top-level section and reset the navigation stack
                    currentRoute = route
                    navPath = .init()
                case .collection, .product:
                    // Push detail routes without changing the root section
                    navPath.append(route)
                }
    }
    
    func popToRoot() {
        navPath = .init()
    }
}

struct RouterView<Content: View>: View {
    @EnvironmentObject var router: AppRouter
    @ViewBuilder let content: () -> Content   // ✅ Add @ViewBuilder

    var body: some View {
        NavigationStack(path: $router.navPath) {
            content()
                .navigationDestination(for: AppRouter.Route.self) { route in
                    switch route {
                    case .home:
                        EmptyView()
                    case .collection(let id):
                        CollectionView(collectionId: id)
                    case .product(let id):
                        ProductView(productId: id)
                    case .search:
                        Text("Search View")
                    case .cart:
                        Text("Cart View")
                    case .favorites:
                        Text("Favorites View")
                    case .profile:
                        Text("Profile View")
                    }
                }
        }
    }
}


