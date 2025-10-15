//
//  FiltersView.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//
import SwiftUI

struct FiltersView: View {
    let filters: [String]
    @Binding var selectedFilter: String
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(filters, id: \.self) { filter in
                    Text(filter)
                        .padding(.vertical, 10)
                        .padding(.horizontal)
                        .background(selectedFilter == filter ? .accentColor : Color.gray.opacity(0.3))
                        .foregroundColor(selectedFilter == filter ? .white : .primary)
                        .cornerRadius(25)
                        .font(.subheadline.bold())
                        .shadow(color: selectedFilter == filter ? .accentColor.opacity(0.3) : .clear, radius: 5, x: 0, y: 2)
                        .onTapGesture {
                            selectedFilter = filter
                        }
                }
            }
            .padding()
        }
        .animation(.easeInOut, value: selectedFilter)
        .frame(height: 56)
    }
}

#Preview {
    FiltersView(filters: EventData.filters, selectedFilter: .constant("All"))
}
