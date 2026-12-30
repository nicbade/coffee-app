import PhotosUI
import SwiftUI
import UIKit

struct AddReviewView: View {
    var existing: SavedReview?
    var startingCafe: Cafe?
    var hidesTabBar = true
    var resetsAfterSave = false
    var onSaved: (SavedReview) -> Void

    @Environment(CafeCatalog.self) private var catalog
    @Environment(ReviewService.self) private var reviews
    @Environment(\.dismiss) private var dismiss

    @State private var draft = ReviewDraft()
    @State private var pickerItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var localError: String?
    @State private var didLoad = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                cafePicker
                drinkField
                BeanRatingView(rating: $draft.rating)
                noteField
                FlavorTagPicker(selected: $draft.flavorTags)
                photoSection
                icedToggle
                beanCountryField

                if let message = localError ?? reviews.errorMessage {
                    Text(message)
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                        .accessibilityLabel(message)
                }

                Button {
                    Task { await save() }
                } label: {
                    Text(reviews.isSaving ? "Saving" : "Save review")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(Theme.espresso)
                        .background(Theme.tangerine)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(reviews.isSaving)
                .accessibilityLabel("Save review")
                .accessibilityHint("Saves this cup review.")
            }
            .padding(24)
        }
        .background(Theme.oatCream)
        .navigationTitle(existing == nil ? "Add review" : "Edit review")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.oatCream, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .toolbar(hidesTabBar ? .hidden : .automatic, for: .tabBar)
        .onAppear(perform: loadIfNeeded)
        .onChange(of: pickerItem) { _, item in
            Task { await loadPhoto(item) }
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker { image in
                draft.photoData = image.jpegData(compressionQuality: 0.9)
                draft.removePhoto = false
            }
            .ignoresSafeArea()
        }
    }

    private var cafePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Café")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.espresso)

            if catalog.cafes.isEmpty, draft.cafe == nil {
                Text("Find a café on Explore first.")
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
            } else {
                Picker("Café", selection: cafeSelection) {
                    Text("Pick a café").tag(Optional<String>.none)
                    ForEach(cafeChoices) { cafe in
                        Text(cafe.name).tag(Optional(cafe.placeIdentifier))
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 12)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Theme.espresso, lineWidth: 2)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .tint(Theme.espresso)
                .accessibilityLabel("Café")
                .accessibilityHint("Picks the café for this cup.")
            }

            if let cafe = draft.cafe {
                Text(cafe.name)
                    .font(.headline)
                    .foregroundStyle(Theme.espresso)
                if let address = cafe.address, !address.isEmpty {
                    Text(address)
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                }
            }
        }
    }

    private var drinkField: some View {
        labeledField("Drink") {
            TextField("Drink", text: $draft.drink)
                .textInputAutocapitalization(.words)
                .submitLabel(.next)
        }
    }

    private var icedToggle: some View {
        Toggle(isOn: $draft.isIced) {
            Text("Iced drink")
                .font(.body)
                .foregroundStyle(Theme.espresso)
        }
        .tint(Theme.tangerine)
        .frame(minHeight: 44)
        .accessibilityLabel("Iced drink")
        .accessibilityHint("Marks this cup as iced.")
    }

    private var beanCountryField: some View {
        labeledField("Bean country, optional") {
            TextField("Bean country", text: $draft.beanCountry)
                .textInputAutocapitalization(.words)
                .submitLabel(.next)
        }
    }

    private var noteField: some View {
        labeledField("Note") {
            TextField("Note", text: $draft.note, axis: .vertical)
                .lineLimit(3...8)
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Photo")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.espresso)

            if let data = draft.photoData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, minHeight: 160, maxHeight: 220)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .accessibilityLabel("Selected cup photo")
            } else if let urlString = draft.existingPhotoURL, !draft.removePhoto, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        Theme.oatCream
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 160, maxHeight: 220)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Saved cup photo")
            }

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text("Choose photo")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(Theme.espresso)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Theme.espresso, lineWidth: 2)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .accessibilityLabel("Choose photo")
            .accessibilityHint("Picks a photo of this cup from your library.")

            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button {
                    showCamera = true
                } label: {
                    Text("Take photo")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(Theme.espresso)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Theme.espresso, lineWidth: 2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityLabel("Take photo")
                .accessibilityHint("Opens the camera for a photo of this cup.")
            }

            if draft.photoData != nil || (draft.existingPhotoURL != nil && !draft.removePhoto) {
                Button("Remove photo") {
                    draft.photoData = nil
                    draft.removePhoto = true
                    pickerItem = nil
                }
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Theme.espresso)
                .accessibilityLabel("Remove photo")
            }
        }
    }

    private var cafeChoices: [Cafe] {
        var cafes = catalog.cafes
        if let cafe = draft.cafe, !cafes.contains(where: { $0.placeIdentifier == cafe.placeIdentifier }) {
            cafes.insert(cafe, at: 0)
        }
        return cafes
    }

    private var cafeSelection: Binding<String?> {
        Binding(
            get: { draft.cafe?.placeIdentifier },
            set: { identifier in
                draft.cafe = cafeChoices.first { $0.placeIdentifier == identifier }
            }
        )
    }

    private func labeledField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.espresso)
            content()
                .font(.body)
                .padding(12)
                .frame(minHeight: 44)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Theme.espresso, lineWidth: 2)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(Theme.espresso)
                .accessibilityLabel(title)
        }
    }

    private func resetForm() {
        draft = ReviewDraft()
        pickerItem = nil
        localError = nil
        didLoad = false
        loadIfNeeded()
    }

    private func loadIfNeeded() {
        guard !didLoad else { return }
        didLoad = true
        reviews.errorMessage = nil
        if let existing {
            draft.cafe = cafeFromRecord(existing.cafe) ?? startingCafe
            draft.drink = existing.review.drink
            draft.isIced = existing.review.isIced
            draft.beanCountry = existing.review.beanCountry ?? ""
            draft.rating = existing.review.rating
            draft.flavorTags = Set(existing.review.flavorTags)
            draft.note = existing.review.note ?? ""
            draft.existingPhotoURL = existing.review.photo
        } else if let startingCafe {
            draft.cafe = startingCafe
        }
    }

    private func cafeFromRecord(_ record: CafeRecord) -> Cafe? {
        if let match = catalog.cafes.first(where: { $0.placeIdentifier == record.placeIdentifier }) {
            return match
        }
        guard let identifier = record.placeIdentifier, !identifier.isEmpty else { return nil }
        return Cafe(
            placeIdentifier: identifier,
            name: record.name,
            coordinate: .init(latitude: record.lat, longitude: record.lng),
            address: record.address
        )
    }

    private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self) {
            draft.photoData = data
            draft.removePhoto = false
        }
    }

    private func save() async {
        localError = nil
        do {
            let saved = try await reviews.save(draft: draft, existing: existing)
            onSaved(saved)
            if resetsAfterSave {
                resetForm()
            } else {
                dismiss()
            }
        } catch {
            localError = error.localizedDescription
        }
    }
}
