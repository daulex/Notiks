//
//  BottomOverlayBar.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//


import SwiftUI

struct BottomOverlayBar: View {
    @Binding var path: NavigationPath
    @Binding var showProfileOverlay: Bool
    @Binding var isMenuOpen: Bool
    var scrollOffset: CGFloat

    var body: some View {
        VStack {
            Spacer()
            HStack {
                if showProfileOverlay {
                    ProfileOverlay(path: $path, showProfileOverlay: $showProfileOverlay)
                }
                Spacer()
                MenuOverlay(isMenuOpen: $isMenuOpen, scrollOffset: scrollOffset)
            }
            .padding(.horizontal, 16)
            .padding(.bottom)
        }
        .animation(.easeInOut, value: scrollOffset)
        .zIndex(4)
    }
}

#Preview {
    BottomOverlayBar(
        path: .constant(NavigationPath()),
        showProfileOverlay: .constant(true),
        isMenuOpen: .constant(false),
        scrollOffset: 0
    )
}
