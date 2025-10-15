//
//  UserProfileView.swift
//  Notiks
//
//  Created by kg on 12/10/2025.
//

import SwiftUI

struct UserProfileView: View {
    
    @Binding var path: NavigationPath
    
    // User profile state
    @State private var username: String = "Kirill G"
    @State private var email: String = "kirill@example.com"
    @State private var phone: String = "+371 12345678"
    @State private var profileImageName: String = "u4"
    
    @State private var isEditingProfile: Bool = false
    @State private var searchText: String = ""
    
    // Sample attended events, using your existing EventData
    @State private var attendedEvents: [Event] = EventData.events.filter { !$0.isFeatured }
    
    // Group events by year
    private var groupedEventsByYear: [(year: Int, events: [Event])] {
        Dictionary(grouping: filteredAttendedEvents) { event in
            // Extract year from date string (e.g. "Oct 15, 2025")
            Int(event.date.split(separator: " ").last ?? "") ?? 0
        }
        .sorted { $0.key > $1.key }
        .map { (year: $0.key, events: $0.value) }
    }
    
    // Filtered attended events based on search
    private var filteredAttendedEvents: [Event] {
        if searchText.isEmpty { return attendedEvents }
        return attendedEvents.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.description.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    // Next upcoming event found by earliest date later than today (simple string comparison demo)
    private var nextUpcomingEvent: Event? {
        attendedEvents.first(where: { $0.date >= "Oct 12, 2025" })
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                
                profileHeader
                
                if let nextEvent = nextUpcomingEvent {
                    upcomingEventCard(event: nextEvent)
                }
                
                searchBar
                
                eventHistorySection
                
            }
            .padding()
        }
        .navigationTitle("User Profile")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isEditingProfile) {
            ProfileEditView(
                username: $username,
                email: $email,
                phone: $phone,
                profileImageName: $profileImageName,
                isPresented: $isEditingProfile)
        }
    }
    
    // MARK: - Profile Header (horizontal compact layout)
    private var profileHeader: some View {
        HStack(spacing: 20) {
            Image(profileImageName)
                .resizable()
                .scaledToFill()
                .frame(width: 96, height: 96)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
                .shadow(radius: 4)
                .accessibilityLabel("Profile picture")
            
            VStack(alignment: .leading, spacing: 8) {
                Text(username)
                    .font(.title2)
                    .bold()
                Text(email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(phone)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Button(action: { isEditingProfile = true }) {
                    Text("Edit Profile")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(8)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .buttonStyle(PlainButtonStyle())
                .frame(maxWidth: 140)
                .accessibilityHint("Tap to edit your profile information")
            }
            Spacer()
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(20)
        .animation(.easeInOut, value: username)
    }
    
    // MARK: - Upcoming Event Card with actions
    private func upcomingEventCard(event: Event) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Next Upcoming Event")
                .font(.headline)
            
            
            
            NavigationLink(value: event) {
                EventRow(event)
                    .background(Color(UIColor.systemBackground))
                    .cornerRadius(15)
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())

        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(20)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Upcoming event section with register and share buttons")
    }
    
    // MARK: - Search bar for filtering events
    private var searchBar: some View {
        TextField("Search your events...", text: $searchText)
            .padding(10)
            .background(Color(UIColor.systemGray6))
            .cornerRadius(10)
            .padding(.horizontal, 4)
            .accessibilityLabel("Search events")
            .autocapitalization(.none)
            .disableAutocorrection(true)
    }
    
    // MARK: - Event History Section with grouped expandable years
    private var eventHistorySection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Event History")
                .font(.title3)
                .bold()
            
            ForEach(groupedEventsByYear, id: \.year) { group in
                ExpandableYearGroup(year: group.year, events: group.events, path: $path)
            }
        }
        .animation(.easeInOut, value: groupedEventsByYear.map(\.year))

    }
}



// MARK: - ExpandableYearGroup for event history
struct ExpandableYearGroup: View {
    let year: Int
    let events: [Event]
    @Binding var path: NavigationPath
    
    @State private var isExpanded: Bool = false
    
    var body: some View {
        DisclosureGroup("\(year) (\(events.count) events)", isExpanded: $isExpanded) {
            VStack(spacing: 8) {
                ForEach(events) { event in
                    NavigationLink(value: event) {
                        EventRow(event)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(6)
            .background(Color(UIColor.systemGroupedBackground))
            .cornerRadius(12)
        }
        .accentColor(.accentColor)
        .font(.headline)
    }
}

// MARK: - ProfileEditView presented modally
struct ProfileEditView: View {
    @Binding var username: String
    @Binding var email: String
    @Binding var phone: String
    @Binding var profileImageName: String
    @Binding var isPresented: Bool
    
    @State private var tempUsername: String = ""
    @State private var tempEmail: String = ""
    @State private var tempPhone: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Profile Photo")) {
                    HStack {
                        Spacer()
                        Image(profileImageName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .shadow(radius: 6)
                            .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
                        Spacer()
                    }
                    
                    Button("Change Photo") {
                        // Implement photo picker here
                    }
                }
                
                Section(header: Text("User Info")) {
                    TextField("Username", text: $tempUsername)
                        .autocapitalization(.words)
                        .disableAutocorrection(true)
                    TextField("Email", text: $tempEmail)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    TextField("Phone", text: $tempPhone)
                        .keyboardType(.phonePad)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Save") {
                    saveProfile()
                    isPresented = false
                }
                .disabled(!isValidProfile())
            )
            .onAppear {
                tempUsername = username
                tempEmail = email
                tempPhone = phone
            }
        }
    }
    
    private func saveProfile() {
        username = tempUsername
        email = tempEmail
        phone = tempPhone
        // Save the profile photo change here if implemented
    }
    
    private func isValidProfile() -> Bool {
        !tempUsername.isEmpty && tempEmail.contains("@") && !tempPhone.isEmpty
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        UserProfileView(path: .constant(NavigationPath()))
    }
}
