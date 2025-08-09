import SwiftUI

struct ProductView: View {
    let productId: String
    @StateObject private var viewModel: ProductViewModel
    @EnvironmentObject var router: AppRouter
    
    init(productId: String) {
        self.productId = productId
        self._viewModel = StateObject(wrappedValue: ProductViewModel(productId: productId))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                // Image Gallery
                VStack(alignment: .leading, spacing: 0) {
                    // Main Image with Paging
                    GeometryReader { geometry in
                        TabView(selection: $viewModel.selectedImageIndex) {
                            ForEach(imageUrls.indices, id: \.self) { index in
                                mainImageView(url: imageUrls[index], geometry: geometry)
                                    .tag(index)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                        .frame(height: geometry.size.width * 1.1)
                    }
                    .frame(height: UIScreen.main.bounds.width * 1.1)
                    
                    // Thumbnail Gallery
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(0..<imageUrls.count, id: \.self) { index in
                                thumbnailView(url: imageUrls[index], index: index)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 8)
                    .background(Color(.systemBackground))
                    
                    // Product Details
                    productDetailsView
                }
            }
            
            // Bottom Nav Bar (Reusable component)
            BottomNavBar()
        }
        .overlay {
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
        .navigationTitle(viewModel.product?.title ?? "Product")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private func mainImageView(url: String, geometry: GeometryProxy) -> some View {
        CachedAsyncImage(url: URL(string: url)) { phase in
            Group {
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                } else if phase.error != nil {
                    Color.gray.opacity(0.3)
                        .frame(height: geometry.size.height)
                } else {
                    ProgressView()
                        .frame(height: geometry.size.height)
                }
            }
        }
    }
    
    @ViewBuilder
    private func thumbnailView(url: String, index: Int) -> some View {
        CachedAsyncImage(url: URL(string: url)) { phase in
            Group {
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipped()
                        .cornerRadius(4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(viewModel.selectedImageIndex == index ? Color.blue : Color.clear, lineWidth: 2)
                        )
                        .onTapGesture {
                            withAnimation {
                                viewModel.selectedImageIndex = index
                            }
                        }
                } else {
                    Color.gray.opacity(0.3)
                        .frame(width: 60, height: 60)
                        .cornerRadius(4)
                }
            }
        }
    }
    
    @ViewBuilder
    private var productDetailsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(viewModel.product?.title ?? "Loading...")
                .font(.title2.bold())
            
            Text(viewModel.product?.subtitle ?? "")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            priceView
            
            // Color Selection
            if !viewModel.getAvailableColors().isEmpty {
                colorSelectionView
            }
            
            // Size Selection
            sizeSelectionView
            
            // Add to Cart Button
            Button(action: {
                viewModel.addToCart()
            }) {
                Text("Add to Cart")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.vertical)
            
            // Product Details
            if let description = viewModel.product?.description {
                descriptionView(description: description)
            }
   /*
            // Customer Reviews
            if let reviews = viewModel.product?.reviews, !reviews.isEmpty {
                reviewsView(reviews: reviews)
            }
    */
        }
        .padding()
    }
    
    @ViewBuilder
    private var priceView: some View {
        HStack {
            Text("$\(viewModel.getVariantPrice(), specifier: "%.2f")")
                .font(.title.bold())
            
            if let originalPrice = viewModel.product?.basePrice,
               viewModel.getVariantPrice() < originalPrice {
                Text("$\(originalPrice, specifier: "%.2f")")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .strikethrough()
            }
        }
    }
    
    @ViewBuilder
    private var colorSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Color")
                .font(.headline)
            
            HStack(spacing: 12) {
                ForEach(viewModel.getAvailableColors(), id: \.self) { color in
                    colorButton(color: color)
                }
            }
        }
    }
    
    @ViewBuilder
    private func colorButton(color: String) -> some View {
        Button(action: {
            viewModel.selectColor(color)
        }) {
            Text(color)
                .padding(8)
                .background(
                    viewModel.selectedVariant?.color == color ?
                    Color.blue.opacity(0.2) : Color.clear
                )
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            viewModel.selectedVariant?.color == color ?
                            Color.blue : Color.gray.opacity(0.3),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private var sizeSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Size")
                .font(.headline)
            
            // Responsive grid for sizes
            let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)
            
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(viewModel.getAvailableSizes(), id: \.self) { size in
                    sizeButton(size: size)
                }
            }
        }
    }
    
    @ViewBuilder
    private func sizeButton(size: String) -> some View {
        Button(action: {
            viewModel.selectSize(size)
        }) {
            Text(size)
                .frame(minWidth: 44, minHeight: 44)
                .frame(maxWidth: .infinity)
                .background(
                    viewModel.selectedSize == size ?
                    Color.blue.opacity(0.2) : Color.clear
                )
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            viewModel.selectedSize == size ?
                            Color.blue : Color.gray.opacity(0.3),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private func descriptionView(description: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
                .font(.headline)
            
            Text(description)
                .font(.body)
        }
    }
 /*
    @ViewBuilder
    private func reviewsView(reviews: [Review]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Customer Reviews")
                    .font(.headline)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    
                    let avgRating = reviews.reduce(0.0) { $0 + $1.rating } / Double(reviews.count)
                    Text(String(format: "%.1f", avgRating))
                }
            }
            
            // Review images gallery
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(reviews) { review in
                        if let imageUrl = review.images.first {
                            reviewImageView(url: imageUrl)
                        }
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func reviewImageView(url: String) -> some View {
        CachedAsyncImage(url: URL(string: url)) { phase in
            Group {
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100)
                        .cornerRadius(8)
                } else {
                    Color.gray.opacity(0.3)
                        .frame(width: 100, height: 100)
                        .cornerRadius(8)
                }
            }
        }
    }
  */
    private var imageUrls: [String] {
        if let variant = viewModel.selectedVariant, !variant.imageUrls.isEmpty {
            return variant.imageUrls
        }
        if let urls = viewModel.product?.variants.first(where: { !$0.imageUrls.isEmpty })?.imageUrls, !urls.isEmpty {
            return urls
        }
        return []
    }
}
