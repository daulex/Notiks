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

                Text(event.description)
                    .font(.body)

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

                    // iOS 17+ Map usage with Annotation builder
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



                    Button(action: openInMaps) {
                        HStack {
                            Image(systemName: "car")
                            Text("Navigate with Waze")
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }

                if event.contactPhone != nil || event.contactEmail != nil || event.website != nil {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Contact")
                            .font(.headline)
                        if let phone = event.contactPhone {
                            Text("Phone: \(phone)")
                                .font(.subheadline)
                        }
                        if let email = event.contactEmail {
                            Text("Email: \(email)")
                                .font(.subheadline)
                        }
                        if let website = event.website {
                            Link(destination: website) {
                                Text("Visit Website")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }

                Button("Register Interest") {
                    print("Register interest tapped")
                }
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)

                Spacer(minLength: 30)
            }
            .padding()
        }
        .navigationTitle("Event Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    func openInMaps() {
        let lat = event.latitude
        let lon = event.longitude
        let wazeURL = URL(string: "waze://?ll=\(lat),\(lon)&navigate=yes")!
        let appleMapsURL = URL(string: "http://maps.apple.com/?daddr=\(lat),\(lon)")!

        if UIApplication.shared.canOpenURL(wazeURL) {
            UIApplication.shared.open(wazeURL)
        } else {
            UIApplication.shared.open(appleMapsURL)
        }
    }
}

#Preview {
    EventDetailView(event: EventData.events[0]) // use sample event for preview
}
