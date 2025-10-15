//
//  EventDetailView.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

import SwiftUI
import MapKit

struct EventDetailView: View {
    let event: Event

    @State private var region: MKCoordinateRegion
    @State private var showingNavigationOptions = false

    init(event: Event) {
        self.event = event
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: event.latitude, longitude: event.longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Featured Cover Photo if available
                if let coverPhoto = event.coverPhoto, !coverPhoto.isEmpty {
                    GeometryReader { geo in
                        Image(coverPhoto)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: geo.size.width, height: 220)
                            .clipped()
                            .cornerRadius(12)
                            .shadow(radius: 4)
                    }
                    .frame(height: 220)

                }

                Text(event.title)
                    .font(.largeTitle)
                    .bold()

                Text(event.category)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack {
                    Image(systemName: "calendar")
                    Text(event.date)
                    Spacer()
                    Image(systemName: "clock")
                    Text("\(event.startTime) - \(event.endTime)")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)

                HStack {
                    Image(systemName: "mappin.and.ellipse")
                    Text(event.location)
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                
                // Address display below location if present and different
                if let address = event.address, !address.isEmpty && address != event.location {
                    Text(address)
                        .font(.subheadline)
                        .foregroundColor(.secondary.opacity(0.8))
                }


                Text(event.description)
                    .font(.body)

                // Event Photos if any
                PhotoGallery(photos: event.photos)
                
                // Metafields with safe exhaustive handling
                if !event.metaFields.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(event.metaFields) { field in
                            Button(action: {
                                handleMetafieldTap(field)
                            }) {
                                HStack(spacing: 10) {
                                    Image(systemName: sfSymbolName(for: field.type, customLabel: field.customLabel))
                                        .frame(width: 24, height: 24)
                                        .foregroundColor(.white)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(displayLabel(for: field))
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.7))
                                        Text(field.value)
                                            .lineLimit(1)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                    }

                                    Spacer()
                                }
                                .padding()
                                .background(Color.gray)
                                .cornerRadius(10)
                                .shadow(radius: 2)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }


                VStack(alignment: .leading) {
                    Text("Attending")
                        .font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(event.attendees) { attendee in
                                VStack {
                                    Image(attendee.avatar)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 60, height: 60)
                                        .clipShape(Circle())
                                        .shadow(radius: 3)
                                    Text(attendee.name)
                                        .font(.caption)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading) {
                    Text("Location")
                        .font(.headline)

                    Map(initialPosition: .region(region)) {
                        Annotation("Event Location", coordinate: CLLocationCoordinate2D(latitude: event.latitude, longitude: event.longitude)) {
                            VStack {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.red)
                                Text(event.title)
                                    .font(.caption)
                                    .fixedSize()
                            }
                        }
                    }
                    .frame(height: 220)
                    .cornerRadius(12)

                    Button(action: {
                        showingNavigationOptions = true
                    }) {
                        HStack {
                            Image(systemName: "car")
                            Text("Navigate")
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .actionSheet(isPresented: $showingNavigationOptions) {
                        ActionSheet(
                            title: Text("Choose Navigation App"),
                            buttons: navigationButtons()
                        )
                    }
                }

                // Register Interest Button
                Button("Register Interest") {
                    print("Register interest tapped")
                }
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)

                Spacer(minLength: 60)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    func navigationButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = []

        let lat = event.latitude
        let lon = event.longitude

        let wazeURL = URL(string: "waze://?ll=\(lat),\(lon)&navigate=yes")!
        if UIApplication.shared.canOpenURL(wazeURL) {
            buttons.append(.default(Text("Waze")) {
                UIApplication.shared.open(wazeURL)
            })
        }

        buttons.append(.default(Text("Apple Maps")) {
            let appleMapsURL = URL(string: "http://maps.apple.com/?daddr=\(lat),\(lon)")!
            UIApplication.shared.open(appleMapsURL)
        })

        let googleMapsURL = URL(string: "comgooglemaps://?daddr=\(lat),\(lon)&directionsmode=driving")!
        if UIApplication.shared.canOpenURL(googleMapsURL) {
            buttons.append(.default(Text("Google Maps")) {
                UIApplication.shared.open(googleMapsURL)
            })
        }

        buttons.append(.cancel())

        return buttons
    }

    func handleMetafieldTap(_ field: MetaField) {
        switch field.type {
        case .web:
            if let url = URL(string: field.value) {
                UIApplication.shared.open(url)
            }
        case .email:
            if let url = URL(string: "mailto:\(field.value)") {
                UIApplication.shared.open(url)
            }
        case .phone:
            let allowedCharacters = CharacterSet(charactersIn: "+0123456789")
            let filtered = String(field.value.unicodeScalars.filter { allowedCharacters.contains($0) })
            if let url = URL(string: "tel:\(filtered)"), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        case .ticketLink:
            // Handle ticket link as a URL opening
            if let url = URL(string: field.value) {
                UIApplication.shared.open(url)
            }
        case .custom:
            // If custom value is URL openable, open it; else do nothing
            if let url = URL(string: field.value), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
    }

    func displayLabel(for field: MetaField) -> String {
        switch field.type {
        case .custom:
            return field.customLabel ?? "Custom"
        case .email:
            return "Email"
        case .phone:
            return "Phone"
        case .web:
            return "Website"
        case .ticketLink:
            return "Ticket Link"
        }
    }

    func sfSymbolName(for type: MetaFieldType, customLabel: String?) -> String {
        switch type {
        case .phone:
            return "phone.fill"
        case .email:
            return "envelope.fill"
        case .web:
            return "globe"
        case .ticketLink:
            return "creditcard.fill"
        case .custom:
            if let label = customLabel?.lowercased() {
                if label.contains("instagram") { return "camera.fill" }
                if label.contains("telegram") { return "paperplane.fill" }
                if label.contains("facebook") { return "f.square.fill" }
                if label.contains("whatsapp") { return "message.fill" }
                if label.contains("twitter") { return "bird.fill" }
            }
            return "questionmark.circle"
        }
    }
}

#Preview {
    EventDetailView(event: EventData.events[0])
}
