import Foundation

extension Product {
    /// Price formatted as currency for UI display
    var displayPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: basePrice)) ?? "$\(basePrice)"
    }
    
    /// First image URL from the first variant
    var primaryImageUrl: String? {
        variants.first?.imageUrls.first
    }
    
    /// Average customer rating (0 if no reviews)
    var averageRating: Double {
        guard !reviews.isEmpty else { return 0 }
        return reviews.compactMap { $0.rating }.reduce(0, +) / Double(reviews.count)
    }
    
    /// Number of reviews
    var reviewCount: Int {
        reviews.count
    }
    
    /// All unique colors available
    var availableColors: [String] {
        Array(Set(variants.compactMap { $0.color })).sorted()
    }
    
    /// All unique sizes available
    var availableSizes: [String] {
        Array(Set(variants.compactMap { $0.size })).sorted()
    }
}
