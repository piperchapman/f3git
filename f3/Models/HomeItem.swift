enum HomeItem: Identifiable {
    case collection(Collection)
    case product(Product)
    
    var id: String {
        switch self {
        case .collection(let collection): return "col_\(collection.id ?? "")"
        case .product(let product): return "prod_\(product.id ?? "")"
        }
    }
}
