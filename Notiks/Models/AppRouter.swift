//
//  AppRouter.swift
//  Notiks
//
//  Created by kg on 15/10/2025.
//


import SwiftUI
import Combine

final class AppRouter: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var eventsPath = NavigationPath()

    func navigateToEvent(_ event: Event) {
        selectedTab = 0
        eventsPath = NavigationPath()
        eventsPath.append(event)
    }
}
