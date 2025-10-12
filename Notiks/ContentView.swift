//
//  ContentView.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

import SwiftUI

// MARK: - BlurView for glassy backgrounds

struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style

    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// MARK: - Scroll offset tracking key

struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Filters View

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

// MARK: - Event Row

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
                .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
        )
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}



// MARK: - Side Menu Overlay with Animation and Gesture

struct SideMenuOverlayView: View {
    @Binding var isOpen: Bool
    let toggleAction: () -> Void
    @Binding var show: Bool
    @Binding var currentOffset: CGFloat
    let width: CGFloat

    var body: some View {
        Group {
            if show {
                Color.black.opacity(isOpen ? 0.4 : 0)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        toggleAction()
                    }
                    .animation(.easeInOut(duration: 0.25), value: isOpen)

                VStack {
                    SideMenuView(didSelectMenuItem: { item in
                        toggleAction()
                        // Additional handling if needed
                    })
                    .frame(width: width)
                    .background(BlurView(style: .systemMaterial))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: Color.black.opacity(0.20), radius: 10, x: 0, y: 5)
                    .offset(x: min(0, max(-width, (isOpen ? 0 : -width) + currentOffset)))
                    .animation(.easeInOut(duration: 0.25), value: isOpen)
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                if gesture.translation.width < 0 {
                                    currentOffset = gesture.translation.width
                                }
                            }
                            .onEnded { gesture in
                                if gesture.translation.width < -100 {
                                    toggleAction()
                                    currentOffset = 0
                                } else {
                                    withAnimation(.easeOut(duration: 0.25)) {
                                        currentOffset = 0
                                    }
                                }
                            }
                    )
                }
                .frame(maxHeight: .infinity, alignment: .topLeading)
                .edgesIgnoringSafeArea(.vertical)
                .zIndex(10)
            }
        }
    }
}

// MARK: - Main ContentView

struct ContentView: View {
    @State private var events: [Event] = EventData.events

    @State private var selectedFilter: String = "All"
    let filters = ["All", "Markets", "Cycling", "Cultural", "Workshop", "Kids", "Outdoor"]

    @State private var isMenuOpen: Bool = false
    @State private var showMenu: Bool = false
    @State private var currentDragOffset: CGFloat = 0.0

    @State private var scrollOffset: CGFloat = 0.0
    @State private var path: NavigationPath = NavigationPath()

    @State private var currentFeaturedIndex: Int = 0

    var filteredEvents: [Event] {
        events.filter { event in
            selectedFilter == "All" || event.category == selectedFilter
        }
    }

    var featuredEvents: [Event] {
        Array(events.filter { $0.isFeatured })
    }

    @Environment(\.displayScale) private var displayScale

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
                                
                                FeaturedEventsSlider(featuredEvents: featuredEvents, path: $path)
                                    .frame(height: 220)
                                    .padding(.bottom, 12)
                                    .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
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
                }
                .disabled(isMenuOpen)
                .ignoresSafeArea(.all, edges: .all)

                if showMenu {
                    SideMenuOverlayView(
                        isOpen: $isMenuOpen,
                        toggleAction: toggleMenu,
                        show: $showMenu,
                        currentOffset: $currentDragOffset,
                        width: menuWidth)
                    .zIndex(10)
                }

                // Bottom overlays for profile and menu buttons
                VStack {
                    Spacer()
                    HStack {
                        profileOverlay
                        Spacer()
                        menuOverlay
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, bottomInset > 0 ? bottomInset : 20)
                }
                .animation(.easeInOut, value: scrollOffset)
                .zIndex(4)
            }
        }
    }

    var eventList: some View {
        VStack(spacing: 0) {
            ForEach(filteredEvents.indices, id: \.self) { index in
                EventRow(event: filteredEvents[index])
                    .onTapGesture {
                        path.append(filteredEvents[index])
                    }
                if index < filteredEvents.count - 1 {
                    Rectangle()
                        .frame(height: 1 / displayScale)
                        .foregroundColor(Color.gray.opacity(0.3))
                        .edgesIgnoringSafeArea(.horizontal)
                }
            }
        }
        .padding(.vertical, 8)
    }

    var profileOverlay: some View {
        Button {
            path.append(UserProfile())
        } label: {
            HStack {
                Image("u4")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                    .shadow(radius: 3)

                VStack(alignment: .leading) {
                    Text("Welcome back,")
                        .font(.caption.weight(.bold))
                        .fontWeight(.bold)
                        .foregroundColor(Color.black)

                    Text("Kirill G")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Color.black)
                }
                .padding(.vertical, 4)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(BlurView(style: .systemUltraThinMaterial))
            .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
            .opacity(scrollOffset < -5 ? 1 : 0.85)
            .animation(.easeInOut, value: scrollOffset)
            .accessibilityLabel("Profile button, tap to open profile")
        }
        .buttonStyle(.plain)
    }




    var menuOverlay: some View {
        Button(action: toggleMenu) {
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
