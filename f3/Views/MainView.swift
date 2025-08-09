import SwiftUI
import FirebaseAuth

struct MainView: View {
    let user: User
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        VStack(spacing: 0) {
            // Content Area
            switch router.currentRoute {
            case .home:
                HomeView(user: user)
         /*   case .search:
                SearchView()
            case .cart:
                CartView()
            case .favorites:
                FavoritesView()
            case .profile:
                ProfileView(user: user) */
            default:
                EmptyView()
            }
            
            // Bottom NavBar
            BottomNavBar()
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}

struct BottomNavBar: View {
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        HStack {
            NavButton(icon: "house", title: "Home", route: .home)
            NavButton(icon: "magnifyingglass", title: "Search", route: .search)
            NavButton(icon: "cart", title: "Cart", route: .cart)
            NavButton(icon: "heart", title: "Favorites", route: .favorites)
            NavButton(icon: "person", title: "Profile", route: .profile)
        }
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .background(
            Color(.systemBackground)
                .edgesIgnoringSafeArea(.bottom)
        )
    }
}

struct NavButton: View {
    let icon: String
    let title: String
    let route: AppRouter.Route
    
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        Button(action: {
            router.navigateTo(route)
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(.caption)
            }
            .foregroundColor(router.currentRoute == route ? .blue : .gray)
            .frame(maxWidth: .infinity)
        }
    }
}
