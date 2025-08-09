import FirebaseFirestore

struct Product: Identifiable, Codable {
    struct Variant: Identifiable, Codable {
        let id: String
        let color: String?
        let size: String?
        let price: Double?
        let inventory: Int
        let imageUrls: [String]
    }
    
    struct Review: Identifiable, Codable {
        let id: String
        let userId: String
        let rating: Double?
        let comment: String
        let images: [String]
    }
    
    @DocumentID var id: String?
    let title: String
    let subtitle: String
    let description: String
    let basePrice: Double
    let categoryPath: String
    let attributes: [String: [String]]
    let variants: [Variant]
    let reviews: [Review]
    let fitTypes: [String]?
    let createdAt: Date
}
