//
//  MenuOverlay.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//

import SwiftUI

struct MenuOverlay: View {
    @Binding var isMenuOpen: Bool
    var scrollOffset: CGFloat
    
    var body: some View {
        Button(action: { isMenuOpen.toggle() }) {
            Image(systemName: "line.horizontal.3")
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 56, height: 56)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                .opacity(0.85)
                .shadow(color: Color.black.opacity(scrollOffset < -5 ? 0.12 : 0), radius: 6, x: 0, y: 3)
                .opacity(scrollOffset < -5 ? 1 : 0.7)
                .accessibilityLabel("Menu button, tap to open menu")
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MenuOverlay(isMenuOpen: .constant(false), scrollOffset: -10)
}
