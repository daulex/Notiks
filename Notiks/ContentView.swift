//
//  ContentView.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var events: [Event] = EventData.events

    @State private var selectedFilter: String = "All"
    let filters = ["All", "Markets", "Cycling", "Cultural", "Workshops", "Kids", "Outdoor"]

    @State private var isMenuOpen = false
    @State private var showMenu = false
    @State private var currentDragOffset: CGFloat = 0.0

    @State private var scrollOffset: CGFloat = 0.0

    @State private var path = NavigationPath()
    
    @State private var currentFeaturedIndex: Int = 0

    var filteredEvents: [Event] {
        events.filter { event in
            selectedFilter == "All" || event.category == selectedFilter
        }
    }

    var featuredEvents: [Event] {
        Array(events.filter { $0.isFeatured }.prefix(3))
    }

    func toggleMenu() {
        withAnimation(.easeInOut(duration: 0.25)) {
            isMenuOpen.toggle()
            if !isMenuOpen {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    showMenu = false
                }
            } else {
                showMenu = true
            }
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let menuWidth = proxy.size.width * 0.8

            ZStack(alignment: .leading) {
                NavigationStack(path: $path) {
                    VStack(spacing: 0) {
                        topBar
                            .zIndex(3)

                        ScrollView {
                            VStack(spacing: 0) {
                                GeometryReader { geo in
                                    Color.clear.preference(key: ScrollOffsetPreferenceKey.self, value: geo.frame(in: .named("scroll")).minY)
                                }
                                .frame(height: 0)
                                
                                FeaturedEventsSlider(featuredEvents: featuredEvents, path: $path)
                                    .frame(height: 220)
                                    .padding(.bottom, 12)
                                    .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                                    .padding(.horizontal, 12)
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.white.opacity(0.95), .white.opacity(0)]),
                                            startPoint: .top,
                                            endPoint: .bottom)
                                    )
                                
                                FiltersView(filters: filters, selectedFilter: $selectedFilter)
                                    .background(Color(UIColor.systemBackground))
                                    .offset(y: scrollOffset < 0 ? max(0, -scrollOffset) : 0)
                                    .animation(.easeInOut, value: scrollOffset)
                                    .zIndex(2)

                                eventsListView
                                    .padding(.top, 12)
                                    .background(Color(UIColor.systemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                                    .padding(.horizontal)
                                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                            }
                        }
                        .padding(.top)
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
                }
                .disabled(isMenuOpen)
                .ignoresSafeArea(.container, edges: .all)

                if showMenu {
                    SideMenuOverlayView(isMenuOpen: $isMenuOpen, toggleMenu: toggleMenu, showMenu: $showMenu, currentDragOffset: $currentDragOffset, menuWidth: menuWidth)
                        .zIndex(1)
                }
            }
        }
    }
    
    // MARK: - Top Bar
    
    private var topBar: some View {
        HStack {
            Button(action: toggleMenu) {
                Image(systemName: "line.3.horizontal")
                    .font(.title2)
                    .foregroundColor(.primary)
            }

            Spacer()

            Button {
                path.append(UserProfile())
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Welcome back,")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("Kirill G")
                            .font(.headline)
                            .bold()
                    }
                    Image("u4")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                        .shadow(radius: 3)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .padding(.top, 20)
        .padding(.bottom, 10)
        .background(
            Color(UIColor.systemBackground).opacity(0.95)
                .shadow(color: Color.black.opacity(0.07), radius: 5, x: 0, y: 3)
        )
    }
    
    // MARK: - Event List
    
    private var eventsListView: some View {
        VStack(spacing: 0) {
            ForEach(filteredEvents.indices, id: \.self) { index in
                EventRow(event: filteredEvents[index])
                    .onTapGesture {
                        path.append(filteredEvents[index])
                    }
                
            }
        }
        .padding(.vertical, 8)
    }
}

struct EventRow: View {
    let event: Event

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 14) {
                Image(systemName: "calendar.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title3)
                Text(event.date)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(.red)
                    .font(.title3)
                Text(event.location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Text(event.title)
                .font(.headline)
                .foregroundColor(.primary)
                .lineLimit(2)

            Text(event.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
        )
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}

struct FiltersView: View {
    let filters: [String]
    @Binding var selectedFilter: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(filters, id: \.self) { filter in
                    Text(filter)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 22)
                        .background(selectedFilter == filter ? Color.blue : Color.gray.opacity(0.3))
                        .foregroundColor(selectedFilter == filter ? .white : .primary)
                        .cornerRadius(25)
                        .font(.subheadline.bold())
                        .shadow(color: selectedFilter == filter ? Color.blue.opacity(0.3) : .clear, radius: 5, x: 0, y: 2)
                        .onTapGesture {
                            selectedFilter = filter
                        }
                        .animation(.easeInOut, value: selectedFilter)
                }
            }
            .padding(.horizontal)
        }
        .frame(height: 56)
    }
}

struct SideMenuOverlayView: View {
    @Binding var isMenuOpen: Bool
    let toggleMenu: () -> Void
    @Binding var showMenu: Bool
    @Binding var currentDragOffset: CGFloat
    let menuWidth: CGFloat

    var body: some View {
        Group {
            if showMenu {
                Color.black.opacity(isMenuOpen ? 0.4 : 0)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture { toggleMenu() }
                    .animation(.easeInOut(duration: 0.25), value: isMenuOpen)

                SideMenuView(didSelectMenuItem: { menuItem in
                    print("Selected:", menuItem)
                    toggleMenu()
                })
                .frame(width: menuWidth)
                .frame(maxHeight: .infinity, alignment: .topLeading)
                .background(Color(UIColor.secondarySystemBackground))
                .offset(x: min(0, max(-menuWidth, (isMenuOpen ? 0 : -menuWidth) + currentDragOffset)))
                .gesture(
                    DragGesture()
                        .onChanged {
                            if $0.translation.width < 0 {
                                currentDragOffset = $0.translation.width
                            }
                        }
                        .onEnded {
                            if $0.translation.width < -100 {
                                toggleMenu()
                                currentDragOffset = 0
                            } else {
                                withAnimation(.easeOut(duration: 0.25)) {
                                    currentDragOffset = 0
                                }
                            }
                        }
                )
                .animation(.easeInOut(duration: 0.25), value: isMenuOpen)
                .zIndex(1)
            }
        }
    }
}

struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

#Preview {
    ContentView()
}
