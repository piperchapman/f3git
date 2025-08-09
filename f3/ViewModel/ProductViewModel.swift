import Combine
import FirebaseFirestore

class ProductViewModel: ObservableObject {
    @Published var product: Product?
    @Published var selectedVariant: Product.Variant?
    @Published var selectedSize: String?
    @Published var isLoading = false
    @Published var error: Error?
    @Published var selectedImageIndex = 0
    
    private let productId: String
    private let firestoreService = FirestoreService()
    private var cancellables = Set<AnyCancellable>()
    
    init(productId: String) {
        self.productId = productId
        loadProduct()
    }
    
    func loadProduct() {
        isLoading = true
        firestoreService.fetchProduct(id: productId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] product in
                    self?.product = product
                    self?.selectedVariant = product.variants.first
                    self?.selectedSize = self?.getAvailableSizes().first
                }
            )
            .store(in: &cancellables)
    }
    
    func getAvailableSizes() -> [String] {
        guard let product = product else { return [] }
        return Array(Set(product.variants.compactMap { $0.size })).sorted()
    }
    
    func getAvailableColors() -> [String] {
        guard let product = product else { return [] }
        return Array(Set(product.variants.compactMap { $0.color })).sorted()
    }
    
    func selectSize(_ size: String) {
        selectedSize = size
        updateSelectedVariant()
    }
    
    func selectColor(_ color: String) {
        // Find variant with matching color and current size
        updateSelectedVariant()
    }
    
    private func updateSelectedVariant() {
        guard let product = product,
              let size = selectedSize else { return }
        
        // Find variant that matches both size and color if available
        if let color = selectedVariant?.color {
            selectedVariant = product.variants.first {
                $0.size == size && $0.color == color
            }
        } else {
            selectedVariant = product.variants.first { $0.size == size }
        }
    }
    
    func getVariantPrice() -> Double {
        selectedVariant?.price ?? product?.basePrice ?? 0
    }
    
    func addToCart() {
        guard let variant = selectedVariant,
              let size = selectedSize else { return }
        
        // Add to cart logic
        print("Added to cart: \(product?.title ?? "") - \(size)")
    }
}
