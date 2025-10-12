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

    var filteredEvents: [Event] {
        events.filter { event in
            selectedFilter == "All" || event.category == selectedFilter
        }
    }

    var featuredEvent: Event? {
        events.first(where: { $0.isFeatured })
    }

    func toggleMenu() {
        if isMenuOpen {
            withAnimation(.easeInOut(duration: 0.25)) {
                isMenuOpen = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                showMenu = false
            }
        } else {
            showMenu = true
            withAnimation(.easeInOut(duration: 0.25)) {
                isMenuOpen = true
            }
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let menuWidth = proxy.size.width * 0.8

            ZStack(alignment: .leading) {
                NavigationStack(path: $path) {
                    VStack(spacing: 0) {
                        // Fixed top bar with menu and avatar
                        HStack {
                            Button(action: {
                                toggleMenu()
                            }) {
                                Image(systemName: "line.3.horizontal")
                                    .font(.title2)
                                    .foregroundColor(.primary)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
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
                                .frame(width: 40, height: 40)
                                .clipShape(Circle())
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        .background(Color(UIColor.systemBackground).opacity(0.95))
                        .zIndex(3)

                        ScrollView {
                            VStack(spacing: 0) {
                                GeometryReader { geo in
                                    Color.clear
                                        .preference(key: ScrollOffsetPreferenceKey.self,
                                                    value: geo.frame(in: .named("scroll")).minY)
                                }
                                .frame(height: 0)

                                if let featured = featuredEvent {
                                    FeaturedEventView(event: featured)
                                        .opacity(scrollOffset < 0 ? max(0, 1.0 + (scrollOffset / 100)) : 1)
                                        .frame(height: scrollOffset < 0 ? max(0, 200 + scrollOffset) : 200)
                                        .clipped()
                                        .animation(.easeInOut, value: scrollOffset)
                                }

                                FiltersView(filters: filters, selectedFilter: $selectedFilter)
                                    .background(Color(UIColor.systemBackground))
                                    .offset(y: scrollOffset < 0 ? max(0, -scrollOffset) : 0)
                                    .animation(.easeInOut, value: scrollOffset)
                                    .zIndex(2)

                                VStack(spacing: 10) {
                                    ForEach(filteredEvents) { event in
                                        EventRow(event: event)
                                            .onTapGesture {
                                                path.append(event)
                                            }
                                    }
                                }
                                .padding(.top)
                                .background(Color(UIColor.systemGroupedBackground))
                            }
                        }
                        .coordinateSpace(name: "scroll")
                        .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                            scrollOffset = value
                        }
                    }
                    .navigationBarHidden(true)
                    .navigationDestination(for: Event.self) { event in
                        EventDetailView(event: event)
                    }

                }
                .disabled(isMenuOpen)
                .ignoresSafeArea(.container, edges: .all)

                if showMenu {
                    Color.black.opacity(isMenuOpen ? 0.4 : 0)
                        .edgesIgnoringSafeArea(.all)
                        .onTapGesture {
                            toggleMenu()
                        }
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
                            .onChanged { value in
                                if value.translation.width < 0 {
                                    currentDragOffset = value.translation.width
                                }
                            }
                            .onEnded { value in
                                if value.translation.width < -100 {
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
}

struct EventRow: View {
    let event: Event

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "calendar.circle.fill")
                    .foregroundColor(.blue)
                Text(event.date)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(.red)
                Text(event.location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Text(event.title)
                .font(.headline)
                .foregroundColor(.primary)
            Text(event.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 6)
        .padding(.horizontal)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
}

struct FeaturedEventView: View {
    let event: Event

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Featured Event")
                .font(.headline)
                .padding(.horizontal)
            VStack(alignment: .leading, spacing: 6) {
                Text(event.title)
                    .font(.title3)
                    .bold()
                Text(event.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                HStack {
                    Image(systemName: "calendar")
                    Text(event.date)
                    Spacer()
                    Image(systemName: "mappin.and.ellipse")
                    Text(event.location)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
}

struct FiltersView: View {
    let filters: [String]
    @Binding var selectedFilter: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(filters, id: \.self) { filter in
                    Text(filter)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(selectedFilter == filter ? Color.blue.opacity(0.8) : Color.gray.opacity(0.3))
                        .foregroundColor(selectedFilter == filter ? .white : .primary)
                        .cornerRadius(20)
                        .onTapGesture {
                            selectedFilter = filter
                        }
                }
            }
            .padding(.horizontal)
        }
        .frame(height: 50)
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
