import SwiftUI

struct FeaturedEventsSlider: View {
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
                                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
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
                        .tag(index) // tag for selection binding
                        .padding(.horizontal, 6)
                        .onTapGesture {
                            path.append(event)
                        }
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 200)

                // Page indicator dots that adjust dynamically to featuredEvents count
                HStack(spacing: 8) {
                    ForEach(0..<featuredEvents.count, id: \.self) { i in
                        Circle()
                            .fill(currentIndex == i ? Color.blue : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut, value: currentIndex)
                    }
                }
                .padding(.bottom, 4)
            }
        }
    }
}

#Preview {
    NavigationStack {
        FeaturedEventsSlider(featuredEvents: EventData.events.filter { $0.isFeatured }, path: .constant(NavigationPath()))
            .padding()
    }
}
