import SwiftUI
import FirebaseAuth
import Combine

struct HomeView: View {
    let user: User
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Welcome, \(user.displayName ?? "User")!")
                    .font(.title2.bold())
                
                Spacer()
                
                Button("Sign Out") {
                    authViewModel.signOut()
                }
                .foregroundColor(.red)
            }
            .padding()
            
            // Content Grid
            GeometryReader { geometry in
                ScrollView {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(minimum: 150), spacing: 16),
                            GridItem(.flexible(minimum: 150), spacing: 16)
                        ],
                        spacing: 16
                    ) {
                        ForEach(viewModel.items) { item in
                            switch item {
                            case .collection(let collection):
                                CollectionGridItem(collection: collection)
                                    .frame(height: geometry.size.width / 2)
                                    .onTapGesture {
                                        router.navigateTo(.collection(collection.id ?? "" ))
                                    }
                            case .product(let product):
                                ProductGridItem(product: product)
                                    .frame(height: geometry.size.width / 2 * 1.4)
                                    .onTapGesture {
                                        router.navigateTo(.product(product.id ?? "" ))
                                    }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .overlay {
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
        .onAppear {
            if viewModel.items.isEmpty {
                viewModel.loadFeaturedItems()
            }
        }
    }
}

struct CollectionGridItem: View {
    let collection: Collection
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            CachedAsyncImage(url: URL(string: collection.imageUrls.first ?? "")) { phase in
                Group {
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        Color.gray.opacity(0.3)
                    }
                }
            }
            .clipped()
            
            Text(collection.name)
                .font(.headline)
                .foregroundColor(.white)
                .padding(8)
                .background(Color.black.opacity(0.7))
                .cornerRadius(4)
                .padding(8)
        }
        .cornerRadius(10)
        .shadow(radius: 2)
    }
}

struct ProductGridItem: View {
    let product: Product
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CachedAsyncImage(url: URL(string: product.variants.first(where: { !$0.imageUrls.isEmpty })?.imageUrls.first ?? "")) { phase in
                Group {
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.gray)
                    default:
                        ProgressView()
                    }
                }
            }
            .frame(height: 150)
            .clipped()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(product.title)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(product.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                Text("$\(product.basePrice, specifier: "%.2f")")
                    .font(.body.bold())
                    .padding(.top, 4)
            }
            .padding([.horizontal, .bottom], 8)
        }
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(radius: 2)
    }
}
