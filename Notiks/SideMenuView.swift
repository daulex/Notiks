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
        VStack(alignment: .leading, spacing: 20) {
            Text("Notik")
                .font(.largeTitle)
                .bold()
                .padding(.top, 40)
                .padding(.leading, 20)
            
            Divider()
            
            Button(action: { didSelectMenuItem("Home") }) {
                Label("Home", systemImage: "house")
                    .font(.headline)
                    .padding(.leading, 20)
            }
            
            Button(action: { didSelectMenuItem("My Events") }) {
                Label("My Events", systemImage: "calendar")
                    .font(.headline)
                    .padding(.leading, 20)
            }
            
            Button(action: { didSelectMenuItem("Submit Event") }) {
                Label("Submit Event", systemImage: "square.and.pencil")
                    .font(.headline)
                    .padding(.leading, 20)
            }
            
            Button(action: { didSelectMenuItem("Settings") }) {
                Label("Settings", systemImage: "gear")
                    .font(.headline)
                    .padding(.leading, 20)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.systemBackground))
        .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    SideMenuView(didSelectMenuItem: { _ in })
}
