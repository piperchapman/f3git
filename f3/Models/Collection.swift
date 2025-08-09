import FirebaseFirestore

struct Collection: Identifiable, Codable {
    @DocumentID var id: String?
    let name: String
    let path: String
    let imageUrls: [String]
    let parent: String?
    let isFeatured: Bool
}
