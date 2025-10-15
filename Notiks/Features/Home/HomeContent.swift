//
//  ScrollContent.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//


import SwiftUI

struct HomeContent: View {
    @Binding var path: NavigationPath
    @Binding var scrollOffset: CGFloat
    let bottomInset: CGFloat
    let filters: [String]
    @Binding var selectedFilter: String
    let featuredEvents: [Event]
    let filteredEvents: [Event]

    struct ScrollOffsetPreferenceKey: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
            value = nextValue()
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                GeometryReader { geo in
                    Color.clear.preference(
                        key: ScrollOffsetPreferenceKey.self,
                        value: geo.frame(in: .named("scroll")).minY
                    )
                }
                .frame(height: 0)

                FeaturedEventSlider(featuredEvents: featuredEvents, path: $path)
                    .frame(height: 220)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [.white.opacity(0.95), .white.opacity(0)]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                FiltersView(filters: filters, selectedFilter: $selectedFilter)
                    .background(Color(UIColor.systemBackground))
                    .offset(y: scrollOffset < 0 ? max(0, -scrollOffset) : 0)
                    .animation(.easeInOut, value: scrollOffset)
                    .zIndex(2)

                EventList(events: filteredEvents, path: $path)
                    .padding(.top, 12)
                    .background(Color(UIColor.systemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    .padding(.horizontal, 4)
                    .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
                    .padding(.bottom, bottomInset + 80)
            }
        }
        .coordinateSpace(name: "scroll")
        .onPreferenceChange(ScrollOffsetPreferenceKey.self) { scrollOffset = $0 }
    }
}

#Preview {
    // Provide sample data for preview
    HomeContent(
        path: .constant(NavigationPath()),
        scrollOffset: .constant(0),
        bottomInset: 0,
        filters: EventData.filters,
        selectedFilter: .constant("All"),
        featuredEvents: EventData.events.filter { $0.isFeatured },
        filteredEvents: EventData.events
    )
}
