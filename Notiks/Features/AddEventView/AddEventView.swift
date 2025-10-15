//
//  AddEventView.swift
//  Notiks
//
//  Created by kg on 15/10/2025.
//


import SwiftUI
import PhotosUI

struct AddEventView: View {
    @EnvironmentObject var router: AppRouter
    @Environment(\.dismiss) private var dismiss
    
    // Event fields
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var date: Date = .now
    @State private var location: String = ""
    @State private var address: String = ""
    @State private var category: String = "All"
    @State private var isFeatured: Bool = false
    @State private var startTime: Date = .now
    @State private var endTime: Date = .now.addingTimeInterval(3600)
    @State private var latitude: String = ""
    @State private var longitude: String = ""
    
    // Photos
    @State private var coverPhotoItem: PhotosPickerItem? = nil
    @State private var coverPhotoData: Data? = nil
    
    @State private var photoItems: [PhotosPickerItem] = []
    @State private var photoDataArray: [Data] = []
    
    // Meta fields management
    @State private var metaFields: [MetaField] = []
    @State private var showingMetaFieldSheet = false
    
    // Meta field temp values for add/edit
    @State private var editingMetaFieldIndex: Int? = nil
    @State private var metaType: MetaFieldType = .web
    @State private var metaCustomLabel: String = ""
    @State private var metaValue: String = ""

    private let categories = EventData.filters
    
    // Validation state
    @State private var showValidation: Bool = false
    
    @FocusState private var focusedField: Field?

    enum Field: Hashable {
        case title
        case description
        case location
        case newMetaValue
    }

    
    var body: some View {
        NavigationStack {
            Form {
                Section("Event Info") {
                    TextField("Title", text: $title)
                        .autocapitalization(.words)
                    
                    validationMessage(showValidation && !isTitleValid, "Title cannot be empty")
                    
                    
                    
                    TextEditor(text: $description)
                        .frame(minHeight: 80)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
                        .cornerRadius(8)
                    if showValidation {
                        validationMessage(!isDescriptionValid, "Description cannot be empty")
                    }
                    
                    Toggle("Featured Event", isOn: $isFeatured)
                }

                
                Section("Featured Image") {
                    PhotosPicker(
                        selection: $coverPhotoItem,
                        matching: .images,
                        photoLibrary: .shared()) {
                        HStack {
                            Text(coverPhotoData == nil ? "Select Cover Photo" : "Change Cover Photo")
                            Spacer()
                            if let data = coverPhotoData, let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .onChange(of: coverPhotoItem) { oldItem, newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                coverPhotoData = data
                            }
                        }
                    }

                }
                
                Section("Photos") {
                    PhotosPicker(
                        selection: $photoItems,
                        maxSelectionCount: 5,
                        matching: .images,
                        photoLibrary: .shared()) {
                        Text("Select up to 5 photos")
                    }
                    .onChange(of: photoItems) { oldItems, newItems in
                        Task {
                            photoDataArray.removeAll()
                            for item in newItems {
                                if let data = try? await item.loadTransferable(type: Data.self) {
                                    photoDataArray.append(data)
                                }
                            }
                        }
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(photoDataArray.indices, id: \.self) { index in
                                if let uiImage = UIImage(data: photoDataArray[index]) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .cornerRadius(10)
                                        .overlay(
                                            Button(action: {
                                                photoDataArray.remove(at: index)
                                                photoItems.remove(at: index)
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.white)
                                                    .background(.black.opacity(0.7))
                                                    .clipShape(Circle())
                                            }
                                            .offset(x: 12, y: -12)
                                            , alignment: .topTrailing
                                        )
                                }
                            }
                        }
                    }
                    .frame(height: 100)
                }
                
                Section("Date & Time") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.compact)
                    
                    DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)
                    
                    DatePicker("End Time", selection: $endTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)

                    if showValidation {
                        validationMessage(!isTimeValid, "End time must be after start time")
                    }
                }
                
                Section("Location") {
                    TextField("Location name", text: $location)
                        .autocapitalization(.words)
                        

                    if showValidation {
                        validationMessage(!isLocationValid, "Location cannot be empty")
                    }
                    
                    TextField("Address (optional)", text: $address)
                        .autocapitalization(.words)
                    
                    HStack {
                        TextField("Latitude", text: $latitude)
                            .keyboardType(.decimalPad)
                        TextField("Longitude", text: $longitude)
                            .keyboardType(.decimalPad)
                    }
                }
                
                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { cat in
                            Text(cat).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Meta Fields") {
                    if metaFields.isEmpty {
                        Text("No meta fields added").foregroundColor(.secondary)
                    } else {
                        ForEach(metaFields.indices, id: \.self) { idx in
                            let mf = metaFields[idx]
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(mf.type == .custom ? (mf.customLabel ?? "Custom") : mf.type.rawValue.capitalized)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(mf.value)
                                }
                                Spacer()
                                Button {
                                    loadMetaFieldForEdit(index: idx)
                                } label: {
                                    Image(systemName: "pencil")
                                }
                                Button(role: .destructive) {
                                    metaFields.remove(at: idx)
                                } label: {
                                    Image(systemName: "trash")
                                }
                            }
                        }
                    }
                    Button("Add Meta Field") {
                        resetMetaFieldInputs()
                        showingMetaFieldSheet = true
                    }
                }
            }
            .navigationTitle("Add New Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        showValidation = true  // Enable validation display on save attempt
                        if isValid {
                            saveEvent()
                        }
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        resetForm()
                        router.selectedTab = 0
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingMetaFieldSheet) {
                NavigationStack {
                    Form {
                        Picker("Meta field type", selection: $metaType) {
                            ForEach(MetaFieldType.allCases, id: \.self) { type in
                                Text(type.rawValue.capitalized).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        if metaType == .custom {
                            TextField("Custom label", text: $metaCustomLabel)
                        }
                        
                        TextField("Value", text: $metaValue)
                            .autocapitalization(.none)
                            .keyboardType(metaType == .phone ? .phonePad : .default)
                            .focused($focusedField, equals: .newMetaValue)

                        Spacer()
                    }
                    .navigationTitle(editingMetaFieldIndex == nil ? "Add Meta Field" : "Edit Meta Field")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                saveMetaField()
                            }
                            .disabled(metaValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                                      (metaType == .custom && metaCustomLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
                        }
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                showingMetaFieldSheet = false
                            }
                        }
                    }
                }
                .onAppear {
                    focusedField = .newMetaValue
                }
            }
        }
        .interactiveDismissDisabled(!isValid)
    }
    
    // MARK: Validation computed properties
    private var isTitleValid: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var isDescriptionValid: Bool { !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var isLocationValid: Bool { !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var isTimeValid: Bool { startTime <= endTime }
    private var isValid: Bool {
        isTitleValid && isDescriptionValid && isLocationValid && isTimeValid &&
        isValidLatitudeLatitude && isValidLongitudeLongitude
    }
    private var isValidLatitudeLatitude: Bool { Double(latitude) != nil || latitude.isEmpty }
    private var isValidLongitudeLongitude: Bool { Double(longitude) != nil || longitude.isEmpty }
    
    // MARK: Validation helper
    @ViewBuilder
    private func validationMessage(_ condition: Bool, _ message: String) -> some View {
        if condition {
            Text(message)
                .font(.footnote)
                .foregroundColor(.red)
                .padding(.horizontal, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
                .animation(.easeInOut, value: condition)
        }
    }
    
    // MARK: Meta Field sheet helpers
    
    private func resetMetaFieldInputs() {
        editingMetaFieldIndex = nil
        metaType = .web
        metaCustomLabel = ""
        metaValue = ""
    }
    
    private func loadMetaFieldForEdit(index: Int) {
        let mf = metaFields[index]
        editingMetaFieldIndex = index
        metaType = mf.type
        metaCustomLabel = mf.customLabel ?? ""
        metaValue = mf.value
        showingMetaFieldSheet = true
    }
    
    private func saveMetaField() {
        let field = MetaField(
            id: editingMetaFieldIndex != nil ? metaFields[editingMetaFieldIndex!].id : UUID(),
            type: metaType,
            customLabel: metaType == .custom ? metaCustomLabel.trimmingCharacters(in: .whitespacesAndNewlines) : nil,
            value: metaValue.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        if let index = editingMetaFieldIndex {
            metaFields[index] = field
        } else {
            metaFields.append(field)
        }
        showingMetaFieldSheet = false
    }
    
    // MARK: Save event
    
    private func saveEvent() {
        let df = DateFormatter()
        df.dateStyle = .medium
        let dateString = df.string(from: date)
        
        let tf = DateFormatter()
        tf.timeStyle = .short
        let startTimeStr = tf.string(from: startTime)
        let endTimeStr = tf.string(from: endTime)
        
        let lat = Double(latitude) ?? 0.0
        let lon = Double(longitude) ?? 0.0
        
        // Save selected cover photo in asset or convert to a filename placeholder
        // For demo, save image data as base64 or simply omit conversion here
        
        // Photos images also need persistence or upload processes based on your app design
        
        let coverPhotoName = coverPhotoData != nil ? "coverPhoto.jpg" : nil
        let photosNames: [String]? = photoDataArray.isEmpty ? nil : photoDataArray.indices.map { "photo\($0).jpg" }
        
        let newEvent = Event(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            date: dateString,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            address: address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : address.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            isFeatured: isFeatured,
            attendees: [],
            startTime: startTimeStr,
            endTime: endTimeStr,
            latitude: lat,
            longitude: lon,
            metaFields: metaFields,
            coverPhoto: coverPhotoName,
            photos: photosNames
        )
        
        print("Saved event: \(newEvent)")
        // Implement your actual event saving mechanism here
        
        dismiss()
    }
    private func resetForm() {
        title = ""
        description = ""
        date = .now
        location = ""
        address = ""
        category = "All"
        isFeatured = false
        startTime = .now
        endTime = .now.addingTimeInterval(3600)
        latitude = ""
        longitude = ""
        coverPhotoItem = nil
        coverPhotoData = nil
        photoItems = []
        photoDataArray = []
        metaFields = []
        showValidation = false
        // reset meta field temp states too if needed
        editingMetaFieldIndex = nil
        metaType = .web
        metaCustomLabel = ""
        metaValue = ""
    }

}

#Preview {
    AddEventView()
}
