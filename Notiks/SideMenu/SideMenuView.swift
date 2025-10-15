//
//  SideMenuView.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

import SwiftUI

struct SideMenuView: View {
    var didSelectMenuItem: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            // Header with branding and user avatar shortcut
            HStack(spacing: 12) {
                Circle()
                    .fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 56, height: 56)
                    .overlay(Text("N").font(.largeTitle).bold().foregroundColor(.white))
                    .shadow(radius: 5)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Notiks")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Latvia’s Events Hub")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.top, 50)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
            .background(
                LinearGradient(gradient: Gradient(colors: [Color(UIColor.systemBackground), Color(UIColor.systemGray6)]),
                               startPoint: .top,
                               endPoint: .bottom)
            )
            .clipShape(RoundedRectangle(cornerRadius: 25))
            .padding(.horizontal, 12)
            
            Divider()
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            
            // Primary main menu items
            VStack(alignment: .leading, spacing: 16) {
                MenuRow(iconName: "house.fill", title: "Home") { didSelectMenuItem("Home") }
                MenuRow(iconName: "calendar", title: "My Events") { didSelectMenuItem("My Events") }
                MenuRow(iconName: "square.and.pencil", title: "Submit Event") { didSelectMenuItem("Submit Event") }
                MenuRow(iconName: "star.fill", title: "Favorites") { didSelectMenuItem("Favorites") }
                MenuRow(iconName: "map.fill", title: "Nearby") { didSelectMenuItem("Nearby") }
                MenuRow(iconName: "tag.fill", title: "Categories") { didSelectMenuItem("Categories") }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
            
            
            
            Spacer()
            
            // Bottom utilities
            VStack(alignment: .leading, spacing: 16) {
                MenuRow(iconName: "gear", title: "Settings") { didSelectMenuItem("Settings") }
                
                Button(action: {
                    didSelectMenuItem("Logout")
                }) {
                    HStack(spacing: 16) {
                        Image(systemName: "arrow.backward.square.fill")
                            .foregroundColor(.red)
                            .frame(width: 24, height: 24)
                            .font(.headline)
                        Text("Logout")
                            .foregroundColor(.red)
                            .font(.headline)
                    }
                    .padding(.leading, 12)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.systemBackground))
        .edgesIgnoringSafeArea(.all)
    }
}

// Reusable row view for menu entries
fileprivate struct MenuRow: View {
    let iconName: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: iconName)
                    .frame(width: 24, height: 24)
                    .font(.headline)
                    .foregroundColor(.accentColor)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle()) // Tap area
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SideMenuView(didSelectMenuItem: { action in
        print("Menu tapped: \(action)")
    })
}
