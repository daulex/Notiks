//
// ContentView.swift
// Notiks
//
// Created by kg on 12/10/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var router = AppRouter()

    var body: some View {
        TabView(selection: $router.selectedTab) {
            HomeView(path: $router.eventsPath)
                .tag(0)
                .tabItem {
                    Label("Events", systemImage: "calendar")
                }
                .badge(2)

            AddEventView()
                .tag(1)
                .tabItem {
                    Label("Add Event", systemImage: "plus.circle.fill")
                }

            UserProfileView(path: .constant(NavigationPath()))
                .tag(2)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                }
        }
        .environmentObject(router)
    }
}

#Preview {
    ContentView()
}
