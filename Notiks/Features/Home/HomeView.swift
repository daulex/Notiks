//
//  ScrollContent.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//


import SwiftUI

struct HomeView: View {
    @Binding var path: NavigationPath
    @EnvironmentObject var router: AppRouter
    
    
    
    
    @State private var events: [Event] = EventData.events
    @State private var filters: [String] = EventData.filters
    
    @State private var selectedFilter: String = "All"
    @State private var isMenuOpen: Bool = false
    @State private var showProfileOverlay: Bool = true
    
    @State private var scrollOffset: CGFloat = 0.0
    @State private var currentDragOffset: CGFloat = 0.0
    
    var filteredEvents: [Event] {
        events.filter { event in
            selectedFilter == "All" || event.category == selectedFilter
        }
    }
    
    var featuredEvents: [Event] {
        events.filter { $0.isFeatured }
    }

    struct ScrollOffsetPreferenceKey: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
            value = nextValue()
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let bottomInset = proxy.safeAreaInsets.bottom
            
            ZStack(alignment: .leading) {
                NavigationStack(path: $path) {
                    VStack(spacing: 0) {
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
                    .navigationBarHidden(true)
                    .navigationDestination(for: Event.self) { event in
                        EventDetailView(event: event)
                    }
                    .onChange(of: path) {
                        if path.isEmpty {
                            showProfileOverlay = true
                        }
                    }
                }
                .disabled(isMenuOpen)
                .ignoresSafeArea(.all, edges: .all)
                

                

            }
        }
        
    }
}

#Preview {
    // Provide sample data for preview
    HomeView(
        path: .constant(NavigationPath())
    )
}
