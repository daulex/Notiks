import SwiftUI

struct FeaturedEventSlider: View {
    let featuredEvents: [Event]
    @Binding var path: NavigationPath
    @State private var currentIndex: Int = 0

    var body: some View {
        if featuredEvents.isEmpty {
            Color.clear.frame(height: 220)
        } else {
            VStack(spacing: 8) {
                TabView(selection: $currentIndex) {
                    ForEach(Array(featuredEvents.enumerated()), id: \.element.id) { index, event in
                        ZStack {
                            LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.blue.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                                .cornerRadius(16)
                            VStack(alignment: .leading, spacing: 8) {
                                Text(event.title)
                                    .font(.title2.weight(.semibold))
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                Text(event.description)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.85))
                                    .lineLimit(3)
                            }
                            .padding(20)
                        }
                        .tag(index)
                        .padding(.horizontal, 6)
                        .onTapGesture {
                            path.append(event)
                        }
                    }
                }
                .tabViewStyle(.page)
                .frame(height: 200)

                
            }
        }
    }
}

#Preview {
    NavigationStack {
        FeaturedEventSlider(featuredEvents: EventData.events.filter { $0.isFeatured }, path: .constant(NavigationPath()))
            .padding()
    }
}
