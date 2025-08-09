import SwiftUI
import Combine


struct CollectionView: View {
    let collectionId: String
        @StateObject private var viewModel: CollectionViewModel
        
        init(collectionId: String) {
            self.collectionId = collectionId
            _viewModel = StateObject(wrappedValue: CollectionViewModel(collectionId: collectionId))
        }
    var body: some View {
        ScrollView {
            LazyVStack {
                // Child collections
                if !viewModel.childCollections.isEmpty {
                    Section(header: Text("Collections")) {
                        ScrollView(.horizontal) {
                            HStack {
                                ForEach(viewModel.childCollections) { collection in
                                    CollectionGridItem(collection: collection)
                                        .frame(width: 200, height: 150)
                                }
                            }
                        }
                    }
                }
                
                // Products grid
                Section(header: Text("Products")) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                        ForEach(viewModel.products) { product in
                            ProductGridItem(product: product)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(viewModel.collection?.name ?? "Collection")
    }
}

class CollectionViewModel: ObservableObject {
    @Published var collection: Collection?
    @Published var childCollections: [Collection] = []
    @Published var products: [Product] = []
    
    private let firestoreService = FirestoreService()
    private var cancellables = Set<AnyCancellable>()
    
    init(collectionId: String) {
        loadCollection(collectionId)
        loadChildContent(collectionId)
    }
    
    private func loadCollection(_ id: String) {
        firestoreService.fetchCollection(id: id)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] collection in
                    self?.collection = collection
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadChildContent(_ parentId: String) {
        let childCollectionsPublisher = firestoreService.fetchChildCollections(parentId: parentId)
           let productsPublisher = firestoreService.fetchProducts(forCollectionId: parentId)
           
           Publishers.Zip(childCollectionsPublisher, productsPublisher)
               .receive(on: DispatchQueue.main)
               .sink(
                   receiveCompletion: { completion in
                       if case .failure(let error) = completion {
                           print("Failed to load child content: \(error)")
                       }
                   },
                   receiveValue: { [weak self] childCollections, products in
                       self?.childCollections = childCollections
                       self?.products = products
                   }
               )
               .store(in: &cancellables)
       }
   }
