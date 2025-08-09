import SwiftUI

class ImageCache {
    static let shared = NSCache<NSString, UIImage>()
    
    static func getImage(for key: String) -> UIImage? {
        return shared.object(forKey: key as NSString)
    }
    
    static func setImage(_ image: UIImage, for key: String) {
        shared.setObject(image, forKey: key as NSString)
    }
}

struct CachedAsyncImage: View {
    private let url: URL?
    private let content: (AsyncImagePhase) -> AnyView
    private let cacheKey: String
    
    init(url: URL?,
         @ViewBuilder content: @escaping (AsyncImagePhase) -> some View) {
        self.url = url
        self.cacheKey = url?.absoluteString ?? ""
        self.content = { phase in
            AnyView(content(phase))
        }
    }
    
    var body: some View {
        if let url = url, let cachedImage = ImageCache.getImage(for: cacheKey) {
            content(.success(Image(uiImage: cachedImage)))
        } else {
            AsyncImage(url: url) { phase in
                cacheAndRender(phase: phase)
            }
        }
    }
    
    private func cacheAndRender(phase: AsyncImagePhase) -> some View {
        if case .success(let image) = phase, let url = url {
            // Convert SwiftUI Image to UIImage and cache
            let uiImage = image.asUIImage()
            ImageCache.setImage(uiImage, for: url.absoluteString)
        }
        return content(phase)
    }
}

// Helper to convert SwiftUI Image to UIImage
extension Image {
    func asUIImage() -> UIImage {
        let controller = UIHostingController(rootView: self)
        controller.view.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
        
        let image = controller.view.asUIImage()
        controller.view.removeFromSuperview()
        return image
    }
}

extension UIView {
    func asUIImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { context in
            layer.render(in: context.cgContext)
        }
    }
}
