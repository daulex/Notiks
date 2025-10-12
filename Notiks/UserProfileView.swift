import SwiftUI

struct UserProfileView: View {
    // MARK: - Profile data/state
    @State private var username: String = "Kirill G"
    @State private var email: String = "kirill@example.com"
    @State private var phone: String = "+371 12345678"
    @State private var profileImageName: String = "u4"
    
    @State private var isEditingProfile: Bool = false
    @State private var searchText: String = ""
    
    // Sample attended events — replace with real user data
    @State private var attendedEvents: [Event] = EventData.events.filter { !$0.isFeatured }
    
    // Group events by year
    private var groupedEventsByYear: [(year: Int, events: [Event])] {
        Dictionary(grouping: attendedEvents) { event in
            // Simple parser for year from date string (e.g. "Oct 15, 2025")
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
    
    // Next upcoming event found by earliest date later than today (for demo not live)
    private var nextUpcomingEvent: Event? {
        attendedEvents.first(where: { $0.date >= "Oct 12, 2025" }) // simple string compare demo
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                
                profileSection
                
                if let nextEvent = nextUpcomingEvent {
                    upcomingEventSection(nextEvent: nextEvent)
                }
                
                searchBar
                
                eventHistorySection
                
            }
            .padding()
        }
        .navigationTitle("User Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Components
    
    private var profileSection: some View {
        VStack(spacing: 16) {
            Image(profileImageName)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 120)
                .clipShape(Circle())
                .shadow(radius: 6)
                .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
                .accessibilityLabel("Profile picture")

            if isEditingProfile {
                VStack(spacing: 12) {
                    TextField("Username", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.words)
                        .disableAutocorrection(true)
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    TextField("Phone", text: $phone)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.phonePad)
                    
                    Button {
                        withAnimation { isEditingProfile = false }
                        // Save profile info to your model/backend here
                    } label: {
                        Text("Save Profile")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
            } else {
                VStack(spacing: 4) {
                    Text(username)
                        .font(.title2)
                        .bold()
                    Text(email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(phone)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Button {
                    withAnimation { isEditingProfile = true }
                } label: {
                    Text("Edit Profile")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(20)
    }
    
    private func upcomingEventSection(nextEvent: Event) -> some View {
        VStack(spacing: 12) {
            Text("Next Upcoming Event")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            EventRow(event: nextEvent)
                .padding(.bottom, 8)
            
            HStack(spacing: 20) {
                Button {
                    // Navigate or register interest logic
                } label: {
                    Text("Register")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                Button {
                    // Trigger share logic
                } label: {
                    Text("Share")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(10)
                }
            }
        }
        .padding(.horizontal)
    }
    
    private var searchBar: some View {
        TextField("Search your events...", text: $searchText)
            .textFieldStyle(RoundedBorderTextFieldStyle())
            .padding(.horizontal)
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .padding(.bottom, 4)
    }
    
    private var eventHistorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Event History")
                .font(.title3)
                .bold()
                .padding(.horizontal)
            
            // Group events by year with expandable disclosure groups
            
            ForEach(groupedEventsByYear, id: \.year) { group in
                DisclosureGroup("\(group.year) (\(group.events.count) events)") {
                    VStack(spacing: 0) {
                        ForEach(group.events) { event in
                            NavigationLink(value: event) {
                                EventRow(event: event)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                    .background(Color(UIColor.systemGroupedBackground))
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
                .padding(.horizontal)
            }
        }
    }
}

#Preview {
    NavigationStack {
        UserProfileView()
    }
}
