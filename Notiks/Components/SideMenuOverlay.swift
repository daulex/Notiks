//
// SideMenuOverlayView.swift
// Notiks
//
// Created by kg on 14/10/2025.
//

import SwiftUI

struct SideMenuOverlay: View {
    @Binding var isOpen: Bool
    let width: CGFloat
    @Binding var currentOffset: CGFloat
    let toggleAction: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(isOpen ? 0.4 : 0)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    toggleAction()
                }
            
            VStack {
                SideMenuView(didSelectMenuItem: { item in
                    toggleAction()
                    // Additional handling if needed
                })
                .frame(width: width)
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
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .ignoresSafeArea(edges: .all)
        }
    }
}

#Preview {
    SideMenuOverlay(
        isOpen: .constant(true),
        width: 350,
        currentOffset: .constant(0),
        toggleAction: { }
    )
}
