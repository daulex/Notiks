//
//  ProfileOverlay.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//

import SwiftUI

struct ProfileOverlay: View {
    @Binding var path: NavigationPath
    @Binding var showProfileOverlay: Bool
    
    var body: some View {
        Button {
            path.append(UserProfile.shared)
            showProfileOverlay = false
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
            .opacity(0.85)
            .accessibilityLabel("Profile button, tap to open profile")
        }
        .buttonStyle(.plain)
    }
}


#Preview {
    ProfileOverlay(path: .constant(NavigationPath()), showProfileOverlay: .constant(true))
}
