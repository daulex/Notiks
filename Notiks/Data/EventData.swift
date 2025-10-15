//
//  EventData.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//  Updated with Codable-compliant flexible contact metadata structure
//

import Foundation

// MARK: - Attendee Model

struct Attendee: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var avatar: String // name of avatar asset, e.g. "u1"
}

// MARK: - Contact Field Type & Structure

/// Represents the type of contact item.
enum MetaFieldType: String, Codable, CaseIterable {
    case web
    case email
    case phone
    case ticketLink
    case custom
}

/// Represents a single contact info item with optional custom label.
struct MetaField: Identifiable, Hashable, Codable {
    var id: UUID
    var type: MetaFieldType           // .web, .email, .phone, .custom
    var customLabel: String?             // Used only if type == .custom
    var value: String                    // The actual contact detail
}

// MARK: - Event Model

struct Event: Identifiable, Hashable, Codable {
    var id: UUID
    let title: String
    let description: String
    let date: String
    let location: String
    let address: String?
    let category: String
    let isFeatured: Bool
    let attendees: [Attendee]
    let startTime: String
    let endTime: String
    let latitude: Double
    let longitude: Double
    let metaFields: [MetaField]
    let coverPhoto: String?
    let photos: [String]?
    
    static func == (lhs: Event, rhs: Event) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}


// MARK: - Event Data

struct EventData {
    
    static let filters = ["All", "Markets", "Music", "Cycling", "Cultural", "Workshop", "Kids", "Outdoor"]
    
    static let sampleAttendees: [Attendee] = [
        Attendee(id: UUID(), name: "Janina", avatar: "u1"),
        Attendee(id: UUID(), name: "Silvija", avatar: "u2"),
        Attendee(id: UUID(), name: "Aija", avatar: "u3"),
        Attendee(id: UUID(), name: "Mareks", avatar: "u4"),
        Attendee(id: UUID(), name: "Andris", avatar: "u5"),
        Attendee(id: UUID(), name: "Marcis", avatar: "u6")
    ]
    
    static let events: [Event] = [
        
        Event(
            id: UUID(),
            title: "Kalnciema Market",
            description: "Explore Latvia’s best artisan market with local crafts and foods. Lots of unique vendors, live music, and delicious street food. Don’t miss the bread baking demonstration and fresh cheese tastings.",
            date: "Oct 15, 2025",
            location: "Kalnciema Kvartāls",
            address: "Kalnciema iela 35, Rīga",
            category: "Markets",
            isFeatured: true,
            attendees: sampleAttendees,
            startTime: "10:00",
            endTime: "18:00",
            latitude: 56.9510,
            longitude: 24.0960,
            metaFields: [
                MetaField(id: UUID(), type: .phone, customLabel: nil, value: "+371 12345678"),
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "info@kalnciemasmarket.lv"),
                MetaField(id: UUID(), type: .web, customLabel: nil, value: "https://kalnciemasmarket.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Instagram", value: "@kalnciemas_market")
            ],
            coverPhoto: "ev1",
            photos: ["ph1", "ph2", "ph1", "ph2", "ph1", "ph2"]
        ),
        
        Event(
            id: UUID(),
            title: "Cycling Meetup",
            description: "Join fellow cyclists for a scenic ride along the Baltic coast.",
            date: "Oct 18, 2025",
            location: "Jūrmala",
            address: "Jomas iela, Jūrmala",
            category: "Cycling",
            isFeatured: true,
            attendees: Array(sampleAttendees.prefix(3)),
            startTime: "16:00",
            endTime: "20:00",
            latitude: 56.9633,
            longitude: 23.7382,
            metaFields: [
                MetaField(id: UUID(), type: .phone, customLabel: nil, value: "+371 23456789"),
                MetaField(id: UUID(), type: .custom, customLabel: "Telegram", value: "t.me/cycling_lv"),
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "cycling@meetup.lv")
            ],
            coverPhoto: "ev2",
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Folk Music Festival",
            description: "Experience traditional Latvian folk music and dance performed by renowned artists across Latvia.",
            date: "Oct 20, 2025",
            location: "Cēsis",
            address: "Rīgas iela 12, Cēsis",
            category: "Cultural",
            isFeatured: true,
            attendees: Array(sampleAttendees.prefix(4)),
            startTime: "17:00",
            endTime: "23:00",
            latitude: 57.3095,
            longitude: 25.2801,
            metaFields: [
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "info@folkfestival.lv"),
                MetaField(id: UUID(), type: .web, customLabel: nil, value: "https://folkfestival.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Facebook", value: "fb.me/folkfestival")
            ],
            coverPhoto: "ev3",
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Artisan Fair",
            description: "Crafts, workshops, and local art displays in the city center.",
            date: "Oct 22, 2025",
            location: "Liepāja",
            address: "Tirdzniecības iela 10, Liepāja",
            category: "Markets",
            isFeatured: false,
            attendees: Array(sampleAttendees.suffix(4)),
            startTime: "11:00",
            endTime: "19:00",
            latitude: 56.5031,
            longitude: 21.0108,
            metaFields: [
                MetaField(id: UUID(), type: .phone, customLabel: nil, value: "+371 45678901"),
                MetaField(id: UUID(), type: .custom, customLabel: "Website", value: "https://artisanfair.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Instagram", value: "@liepaja_fair")
            ],
            coverPhoto: "ev4",
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Kids Craft Workshop",
            description: "Creative crafting session for kids aged 6–12.",
            date: "Oct 25, 2025",
            location: "Rīga",
            address: "Dzirnavu iela 35, Rīga",
            category: "Kids",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(5)),
            startTime: "14:00",
            endTime: "16:00",
            latitude: 56.9496,
            longitude: 24.1052,
            metaFields: [
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "kids@craft.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "WhatsApp", value: "+371 5678 9012")
            ],
            coverPhoto: "ev5",
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Outdoor Yoga",
            description: "Sunrise yoga session in the city park to connect with nature and relax your mind.",
            date: "Oct 26, 2025",
            location: "Daugavpils",
            address: "Vienības laukums, Daugavpils",
            category: "Outdoor",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(2)),
            startTime: "06:00",
            endTime: "07:30",
            latitude: 55.8763,
            longitude: 26.5362,
            metaFields: [
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "yoga@outdoor.lv"),
                MetaField(id: UUID(), type: .web, customLabel: nil, value: "https://outdooryoga.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Instagram", value: "@outdooryoga_lv")
            ],
            coverPhoto: "ev6",
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Culinary Workshop",
            description: "Learn to cook traditional Latvian dishes with local chefs in an interactive session.",
            date: "Oct 28, 2025",
            location: "Rīga",
            address: nil,
            category: "Workshop",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(4)),
            startTime: "12:00",
            endTime: "15:00",
            latitude: 56.9496,
            longitude: 24.1052,
            metaFields: [
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "cook@culinary.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Instagram", value: "@culinaryworkshop_lv")
            ],
            coverPhoto: nil,
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Night Cycling Tour",
            description: "Experience Riga’s nightlife on bikes with a guided night tour through the city.",
            date: "Oct 30, 2025",
            location: "Rīga",
            address: nil,
            category: "Cycling",
            isFeatured: false,
            attendees: Array(sampleAttendees.suffix(3)),
            startTime: "20:00",
            endTime: "23:00",
            latitude: 56.9496,
            longitude: 24.1052,
            metaFields: [
                MetaField(id: UUID(), type: .phone, customLabel: nil, value: "+371 89012345"),
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "nightcycling@rides.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Telegram", value: "t.me/nightcycling_lv")
            ],
            coverPhoto: nil,
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Autumn Farmers Market",
            description: "Fresh produce and seasonal goods from local farms.",
            date: "Nov 2, 2025",
            location: "Jelgava",
            address: nil,
            category: "Markets",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(4)),
            startTime: "08:00",
            endTime: "16:00",
            latitude: 56.6504,
            longitude: 23.7118,
            metaFields: [
                MetaField(id: UUID(), type: .web, customLabel: nil, value: "https://farmersmarket.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Facebook", value: "fb.me/farmersmarket.lv"),
                MetaField(id: UUID(), type: .phone, customLabel: nil, value: "+371 90123456")
            ],
            coverPhoto: nil,
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Children's Theater",
            description: "A magical play for the little ones with puppets and storytelling.",
            date: "Nov 5, 2025",
            location: "Valmiera",
            address: nil,
            category: "Kids",
            isFeatured: false,
            attendees: Array(sampleAttendees.prefix(3)),
            startTime: "11:00",
            endTime: "12:30",
            latitude: 57.5371,
            longitude: 25.4207,
            metaFields: [
                MetaField(id: UUID(), type: .phone, customLabel: nil, value: "+371 91234567"),
                MetaField(id: UUID(), type: .custom, customLabel: "Instagram", value: "@valmiera_theater")
            ],
            coverPhoto: nil,
            photos: nil
        ),
        
        Event(
            id: UUID(),
            title: "Photography Walk",
            description: "Explore Riga and capture its beauty in this guided photography session.",
            date: "Nov 7, 2025",
            location: "Rīga",
            address: nil,
            category: "Outdoor",
            isFeatured: false,
            attendees: Array(sampleAttendees.suffix(4)),
            startTime: "15:00",
            endTime: "18:00",
            latitude: 56.9496,
            longitude: 24.1052,
            metaFields: [
                MetaField(id: UUID(), type: .email, customLabel: nil, value: "photo@walks.lv"),
                MetaField(id: UUID(), type: .web, customLabel: nil, value: "https://photowalk.lv"),
                MetaField(id: UUID(), type: .custom, customLabel: "Instagram", value: "@riga_photowalks")
            ],
            coverPhoto: nil,
            photos: nil
        )
    ]
}
