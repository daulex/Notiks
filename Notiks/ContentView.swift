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
    
    @State private var selectedFilter: String = "All"
    let filters = ["All", "Markets", "Cycling", "Cultural", "Workshop", "Kids", "Outdoor"]
    
    @State private var isMenuOpen: Bool = false
    @State private var showProfileOverlay: Bool = true
    
    @State private var currentFeaturedIndex: Int = 0
    @State private var scrollOffset: CGFloat = 0.0
    @State private var currentDragOffset: CGFloat = 0.0
    
    var filteredEvents: [Event] {
        events.filter { event in
            selectedFilter == "All" || event.category == selectedFilter
        }
    }
    
    var featuredEvents: [Event] {
        Array(events.filter { $0.isFeatured })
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
            let menuWidth = proxy.size.width * 0.8
            
            ZStack(alignment: .leading) {
                NavigationStack(path: $path) {
                    VStack(spacing: 0) {
                        ScrollView {
                            VStack(spacing: 0) {
                                GeometryReader { geo in
                                    Color.clear.preference(key: ScrollOffsetPreferenceKey.self, value: geo.frame(in: .named("scroll")).minY)
                                }
                                .frame(height: 0)
                                
                                FeaturedEventSlider(featuredEvents: featuredEvents, path: $path)
                                    .frame(height: 220)
                                    .padding(.bottom, 12)
                                    .padding(.horizontal, 12)
                                    .padding(.top, 8)
                                    .background(
                                        LinearGradient(gradient: Gradient(colors: [.white.opacity(0.95), .white.opacity(0)]), startPoint: .top, endPoint: .bottom)
                                    )
                                
                                FiltersView(filters: filters, selectedFilter: $selectedFilter)
                                    .background(Color(UIColor.systemBackground))
                                    .offset(y: scrollOffset < 0 ? max(0, -scrollOffset) : 0)
                                    .animation(.easeInOut, value: scrollOffset)
                                    .zIndex(2)
                                
                                eventList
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
                    .navigationDestination(for: UserProfile.self) { _ in
                        UserProfileView()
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
                    SideMenuOverlayView(
                        isOpen: $isMenuOpen,
                        width: menuWidth,
                        currentOffset: $currentDragOffset,
                        toggleAction: { isMenuOpen.toggle() }
                    )
                    .transition(.move(edge: .leading))
                    .zIndex(10)
                }
                
                VStack {
                    Spacer()
                    HStack {
                        if showProfileOverlay {
                            ProfileOverlay(path: $path, showProfileOverlay: $showProfileOverlay)
                        }
                        Spacer()
                        menuOverlay
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom)
                }
                .animation(.easeInOut, value: scrollOffset)
                .zIndex(4)
            }
        }
    }
    
    var eventList: some View {
        VStack(spacing: 0) {
            ForEach(filteredEvents.indices, id: \.self) { index in
                EventRow(filteredEvents[index])
                    .onTapGesture {
                        path.append(filteredEvents[index])
                    }
            }
        }
        .padding(.bottom)
    }
    
    var menuOverlay: some View {
        Button(action: { isMenuOpen.toggle() }) {
            Image(systemName: "line.horizontal.3")
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.primary)
                .padding(18)
                .background(BlurView(style: .systemMaterial))
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(scrollOffset < -5 ? 0.15 : 0), radius: 10, x: 0, y: 5)
                .opacity(scrollOffset < -5 ? 1 : 0.7)
                .accessibilityLabel("Menu button, tap to open menu")
        }
    }
}


#Preview {
    ContentView()
}
