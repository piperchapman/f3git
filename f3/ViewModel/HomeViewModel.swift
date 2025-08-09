import Combine
import FirebaseFirestore

class HomeViewModel: ObservableObject {
    @Published var items: [HomeItem] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    private let firestoreService = FirestoreService()
    private var cancellables = Set<AnyCancellable>()
    
    func loadFeaturedItems() {
        isLoading = true
        firestoreService.fetchFeaturedItems()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] items in
                    print("Fetched items: \(items)")
                    self?.items = items
                    self?.prefetchImages(for: items)
                }
            )
            .store(in: &cancellables)
    }
    
    func prefetchImages(for items: [HomeItem]) {
        let urls: [URL] = items.flatMap { item in
            switch item {
            case .collection(let col):
                return col.imageUrls.compactMap { URL(string: $0) }
            case .product(let prod):
                if let urlString = prod.variants.first?.imageUrls.first,
                   let url = URL(string: urlString) {
                    return [url]
                }
                return []
            }
        }

        for url in urls {
            let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
            URLSession.shared.dataTask(with: request).resume()
        }
    }

}
