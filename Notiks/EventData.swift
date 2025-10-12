//
//  EventData.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

//
//  EventData.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

import Foundation

struct Attendee: Identifiable {
    let id = UUID()
    let name: String
    let avatar: String // name of avatar asset, e.g., "u1"
}

struct Event: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let date: String
    let location: String
    let category: String
    let isFeatured: Bool
    let attendees: [Attendee]
    let startTime: String
    let endTime: String
    let contactPhone: String?
    let contactEmail: String?
    let website: URL?
    let latitude: Double
    let longitude: Double
}
extension Event: Hashable {
    static func == (lhs: Event, rhs: Event) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct EventData {
    static let sampleAttendees = [
        Attendee(name: "Alice", avatar: "u1"),
        Attendee(name: "Bob", avatar: "u2"),
        Attendee(name: "Carol", avatar: "u3"),
        Attendee(name: "Dave", avatar: "u4"),
        Attendee(name: "Eve", avatar: "u5"),
        Attendee(name: "Frank", avatar: "u6")
    ]

    static let events: [Event] = [
        Event(
            title: "Kalnciema Market",
            description: "Explore Latvia’s best artisan market with local crafts and foods. Lots of unique vendors, live music, and delicious street food. Don’t miss the bread baking demonstration and fresh cheese tastings.",
            date: "Oct 15, 2025",
            location: "Kalnciema iela 35, Rīga",
            category: "Markets",
            isFeatured: true,
            attendees: sampleAttendees,
            startTime: "10:00",
            endTime: "18:00",
            contactPhone: "+371 12345678",
            contactEmail: "info@kalnciemasmarket.lv",
            website: URL(string: "https://kalnciemasmarket.lv"),
            latitude: 56.9510,
            longitude: 24.0960
        ),
        Event(
            title: "Cycling Meetup",
            description: "Join fellow cyclists for a scenic ride along the Baltic coast.",
            date: "Oct 18, 2025",
            location: "Jūrmala",
            category: "Cycling",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(3)),
            startTime: "16:00",
            endTime: "20:00",
            contactPhone: "+371 23456789",
            contactEmail: "cycling@meetup.lv",
            website: nil,
            latitude: 56.9633,
            longitude: 23.7382
        ),
        Event(
            title: "Folk Music Festival",
            description: "Experience traditional Latvian folk music and dance performed by renowned artists across Latvia.",
            date: "Oct 20, 2025",
            location: "Cēsis",
            category: "Cultural",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(4)),
            startTime: "17:00",
            endTime: "23:00",
            contactPhone: "+371 34567890",
            contactEmail: "info@folkfestival.lv",
            website: URL(string: "https://folkfestival.lv"),
            latitude: 57.3095,
            longitude: 25.2801
        ),
        Event(
            title: "Artisan Fair",
            description: "Crafts, workshops, and local art displays in the city center.",
            date: "Oct 22, 2025",
            location: "Liepāja",
            category: "Markets",
            isFeatured: false,
            attendees: Array(sampleAttendees.suffix(4)),
            startTime: "11:00",
            endTime: "19:00",
            contactPhone: "+371 45678901",
            contactEmail: "artisans@fair.lv",
            website: URL(string: "https://artisanfair.lv"),
            latitude: 56.5031,
            longitude: 21.0108
        ),
        Event(
            title: "Kids Craft Workshop",
            description: "Creative crafting session for kids aged 6-12.",
            date: "Oct 25, 2025",
            location: "Rīga",
            category: "Kids",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(5)),
            startTime: "14:00",
            endTime: "16:00",
            contactPhone: "+371 56789012",
            contactEmail: "kids@craft.lv",
            website: nil,
            latitude: 56.9496,
            longitude: 24.1052
        ),
        Event(
            title: "Outdoor Yoga",
            description: "Sunrise yoga session in the city park to connect with nature and relax your mind.",
            date: "Oct 26, 2025",
            location: "Daugavpils",
            category: "Outdoor",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(2)),
            startTime: "06:00",
            endTime: "07:30",
            contactPhone: "+371 67890123",
            contactEmail: "yoga@outdoor.lv",
            website: URL(string: "https://outdooryoga.lv"),
            latitude: 55.8763,
            longitude: 26.5362
        ),
        Event(
            title: "Culinary Workshop",
            description: "Learn to cook traditional Latvian dishes with local chefs in an interactive session.",
            date: "Oct 28, 2025",
            location: "Rīga",
            category: "Workshops",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(4)),
            startTime: "12:00",
            endTime: "15:00",
            contactPhone: "+371 78901234",
            contactEmail: "cook@culinary.lv",
            website: nil,
            latitude: 56.9496,
            longitude: 24.1052
        ),
        Event(
            title: "Night Cycling Tour",
            description: "Experience Riga’s nightlife on bikes with a guided night tour through the city.",
            date: "Oct 30, 2025",
            location: "Rīga",
            category: "Cycling",
            isFeatured: false,
            attendees: Array(sampleAttendees.suffix(3)),
            startTime: "20:00",
            endTime: "23:00",
            contactPhone: "+371 89012345",
            contactEmail: "nightcycling@rides.lv",
            website: nil,
            latitude: 56.9496,
            longitude: 24.1052
        ),
        Event(
            title: "Autumn Farmers Market",
            description: "Fresh produce and seasonal goods from local farms.",
            date: "Nov 2, 2025",
            location: "Jelgava",
            category: "Markets",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(4)),
            startTime: "08:00",
            endTime: "16:00",
            contactPhone: "+371 90123456",
            contactEmail: "farmers@market.lv",
            website: URL(string: "https://farmersmarket.lv"),
            latitude: 56.6504,
            longitude: 23.7118
        ),
        Event(
            title: "Children's Theater",
            description: "A magical play for the little ones with puppets and storytelling.",
            date: "Nov 5, 2025",
            location: "Valmiera",
            category: "Kids",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(3)),
            startTime: "11:00",
            endTime: "12:30",
            contactPhone: "+371 91234567",
            contactEmail: "theater@kids.lv",
            website: nil,
            latitude: 57.5371,
            longitude: 25.4207
        ),
        Event(
            title: "Photography Walk",
            description: "Explore Riga and capture its beauty in this guided photography session.",
            date: "Nov 7, 2025",
            location: "Rīga",
            category: "Outdoor",
            isFeatured: false,
            attendees: Array(sampleAttendees.suffix(4)),
            startTime: "15:00",
            endTime: "18:00",
            contactPhone: "+371 92345678",
            contactEmail: "photo@walks.lv",
            website: URL(string: "https://photowalk.lv"),
            latitude: 56.9496,
            longitude: 24.1052
        )
    ]
}
