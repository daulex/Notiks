//
// ContentView.swift
// Notiks
//
// Created by kg on 12/10/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var path: NavigationPath = NavigationPath()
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
    
    var body: some View {
        GeometryReader { proxy in
            let bottomInset = proxy.safeAreaInsets.bottom
            let menuWidth = proxy.size.width * 0.8
            
            ZStack(alignment: .leading) {
                NavigationStack(path: $path) {
                    VStack(spacing: 0) {
                        HomeContent(
                            path: $path,
                            scrollOffset: $scrollOffset,
                            bottomInset: bottomInset,
                            filters: filters,
                            selectedFilter: $selectedFilter,
                            featuredEvents: featuredEvents,
                            filteredEvents: filteredEvents
                        )
                    }
                    .navigationBarHidden(true)
                    .navigationDestination(for: Event.self) { event in
                        EventDetailView(event: event)
                    }
                    .navigationDestination(for: UserProfile.self) { _ in
                        UserProfileView(path: $path)
                    }
                    .onChange(of: path) {
                        if path.isEmpty {
                            showProfileOverlay = true
                        }
                    }
                }
                .disabled(isMenuOpen)
                .ignoresSafeArea(.all, edges: .all)
                
                if isMenuOpen {
                    SideMenuOverlay(
                        isOpen: $isMenuOpen,
                        width: menuWidth,
                        currentOffset: $currentDragOffset,
                        toggleAction: { isMenuOpen.toggle() }
                    )
                    .transition(.move(edge: .leading))
                    .zIndex(10)
                }
                
                BottomOverlayBar(
                    path: $path,
                    showProfileOverlay: $showProfileOverlay,
                    isMenuOpen: $isMenuOpen,
                    scrollOffset: scrollOffset
                )

            }
        }
    }
}

#Preview {
    ContentView()
}
