//
//  EventList.swift
//  Notiks
//
//  Created by kg on 14/10/2025.
//


import SwiftUI

struct EventList: View {
    let events: [Event]
    @Binding var path: NavigationPath
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(events.indices, id: \.self) { index in
                EventRow(events[index])
                    .onTapGesture {
                        path.append(events[index])
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 4)
            }
        }
        .padding(.bottom)
    }
}

#Preview {
    EventList(events: EventData.events, path: .constant(NavigationPath()))
}
