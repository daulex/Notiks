//
//  UserProfile.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

import Foundation

struct UserProfile: Identifiable, Hashable, Equatable {
    // Single unique id to identify the user profile screen for navigation
    static let sharedID = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!

    let id: UUID

    // Private init to enforce controlled creation (optional)
    private init(id: UUID) {
        self.id = id
    }

    // Public shared instance
    static let shared = UserProfile(id: sharedID)

    // Equatable is synthesized automatically
}
