import FirebaseFirestore
import Combine

class FirestoreService {
    private let db = Firestore.firestore()
    private let cache = NSCache<NSString, CacheEntryObject>() // Use class wrapper
       
       // Class wrapper for cache entries
       final class CacheEntryObject {
           let entry: CacheEntry
           
           init(entry: CacheEntry) {
               self.entry = entry
           }
       }
    struct CacheEntry {
        let data: Any
        let timestamp: Date
    }
    
    func fetchFeaturedItems() -> AnyPublisher<[HomeItem], Error> {
        let collectionsQuery = db.collection("collections")
            .whereField("isFeatured", isEqualTo: true)
            .order(by: "order")
            .limit(to: 6)
        
        let productsQuery = db.collection("products")
            .whereField("isFeatured", isEqualTo: true)
            .order(by: "createdAt", descending: true)
            .limit(to: 12)
        
        return Publishers.Zip(
            fetchQuery(collectionsQuery, as: Collection.self),
            fetchQuery(productsQuery, as: Product.self)
        )
        .map { collections, products in
            var items: [HomeItem] = []
            items.append(contentsOf: collections.map { .collection($0) })
            items.append(contentsOf: products.map { .product($0) })
            return items.shuffled() // Mix collections and products
        }
        .eraseToAnyPublisher()
    }
    
    func fetchCollection(id: String) -> AnyPublisher<Collection, Error> {
         let cacheKey = "collection_\(id)" as NSString
         
         // Check cache
         if let cached = cache.object(forKey: cacheKey) {
             if let collection = cached.entry.data as? Collection {
                 return Just(collection)
                     .setFailureType(to: Error.self)
                     .eraseToAnyPublisher()
             }
         }
         
         return Future<Collection, Error> { promise in
             self.db.collection("collections").document(id).getDocument { snapshot, error in
                 if let error = error {
                     promise(.failure(error))
                     return
                 }
                 
                 do {
                     let collection = try snapshot!.data(as: Collection.self)
                     let entry = CacheEntry(data: collection, timestamp: Date())
                     self.cache.setObject(
                         CacheEntryObject(entry: entry),
                         forKey: cacheKey
                     )
                     promise(.success(collection))
                 } catch {
                     promise(.failure(error))
                 }
             }
         }
         .eraseToAnyPublisher()
     }


    
    private func fetchQuery<T: Decodable>(_ query: Query, as type: T.Type) -> AnyPublisher<[T], Error> {
        Future<[T], Error> { promise in
            query.getDocuments { snapshot, error in
                if let error = error {
                    promise(.failure(error))
                    return
                }
                
                do {
                    let items = try snapshot?.documents.compactMap { document in
                        try document.data(as: type)
                    } ?? []
                    promise(.success(items))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    func fetchChildCollections(parentId: String) -> AnyPublisher<[Collection], Error> {
           let query = db.collection("collections")
               .whereField("parent", isEqualTo: parentId)
           return fetchQuery(query, as: Collection.self)
       }

       // Fetch products that belong to the collection with the given id
       // This resolves the collection to read its path, then queries products by categoryPath
       func fetchProducts(forCollectionId id: String) -> AnyPublisher<[Product], Error> {
           fetchCollection(id: id)
               .flatMap { collection -> AnyPublisher<[Product], Error> in
                   let query = self.db.collection("products")
                       .whereField("categoryPath", isEqualTo: collection.path)
                       .order(by: "createdAt", descending: true)
                   return self.fetchQuery(query, as: Product.self)
               }
               .eraseToAnyPublisher()
       }
    
    // Inside FirestoreService class

    func fetchProduct(id: String) -> AnyPublisher<Product, Error> {
        let cacheKey = "product_\(id)" as NSString
        
        // Check cache first
        if let cached = cache.object(forKey: cacheKey),
           let product = cached.entry.data as? Product {
            return Just(product)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
        return Future<Product, Error> { promise in
            self.db.collection("products").document(id).getDocument { snapshot, error in
                if let error = error {
                    promise(.failure(error))
                    return
                }
                
                do {
                    let product = try snapshot!.data(as: Product.self)
                    
                    // Cache the product
                    let entry = CacheEntry(data: product, timestamp: Date())
                                        self.cache.setObject(
                                            CacheEntryObject(entry: entry),
                                            forKey: cacheKey
                                        )
                    
                    promise(.success(product))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}
