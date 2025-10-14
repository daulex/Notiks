//
//  EventRow.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//

import SwiftUI

struct EventRow: View {
    let event: Event
    init(_ event: Event) {
        self.event = event
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 14) {
                Image(systemName: "calendar.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title3)
                Text(event.date)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(.red)
                    .font(.title3)
                Text(event.location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Text(event.title)
                .font(.headline)
                .foregroundColor(.primary)
                .lineLimit(2)

            Text(event.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
        )
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}
#Preview {
    EventRow(EventData.events.first!)
}
