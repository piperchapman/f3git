import SwiftUI


struct ImageGalleryView: View {
    let imageUrls: [String]
    @Binding var selectedIndex: Int
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                // Main Image
                TabView(selection: $selectedIndex) {
                    ForEach(0..<imageUrls.count, id: \.self) { index in
                        CachedAsyncImage(url: URL(string: imageUrls[index])) { phase in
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
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: geometry.size.width)
                
                // Thumbnail Gallery
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(0..<imageUrls.count, id: \.self) { index in
                            CachedAsyncImage(url: URL(string: imageUrls[index])) { phase in
                                if let image = phase.image {
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 60, height: 60)
                                        .clipped()
                                        .cornerRadius(4)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(selectedIndex == index ? Color.blue : Color.clear, lineWidth: 2)
                                        )
                                        .onTapGesture {
                                            withAnimation {
                                                selectedIndex = index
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
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                .background(Color(.systemBackground))
                .offset(y: geometry.size.width + 8)
            }
            .frame(height: geometry.size.width + 68) // Image height + thumbnail height
        }
        .frame(height: UIScreen.main.bounds.width + 68)
    }
}
