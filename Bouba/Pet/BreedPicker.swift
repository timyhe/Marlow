import SwiftUI

// MARK: - Card that opens the picker

/// "Add breed" with a chevron, or the breed once one is picked. Tapping it opens `BreedSheet`.
struct BreedField: View {
    let breed: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(breed.isEmpty ? "Add breed" : breed)
                    .font(.bouba(.body, .semibold))
                    .foregroundStyle(breed.isEmpty ? Color.textSecondary : Color.primary)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Image("chevron-right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .card(padding: 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel(breed.isEmpty ? "Add breed" : "Breed, \(breed)")
    }
}

// MARK: - Sheet

/// A searchable list of common breeds for the species, in one card. Tapping a breed picks it and closes
/// the sheet. A breed that isn't listed can be added as typed.
struct BreedSheet: View {
    let species: Species
    var onPick: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var selected: String
    /// Set once a breed is tapped, so a second tap while the sheet closes does nothing.
    @State private var closing = false

    init(species: Species, selected: String, onPick: @escaping (String) -> Void) {
        self.species = species
        self.onPick = onPick
        _selected = State(initialValue: selected)
    }

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespaces) }

    private var results: [String] {
        let all = Breeds.list(for: species)
        guard !trimmedQuery.isEmpty else { return all }
        return all.filter { $0.localizedStandardContains(trimmedQuery) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if results.isEmpty {
                    // Not in a scroll view, so it centers in the space the keyboard leaves.
                    emptyState
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView { list }
                        .scrollDismissesKeyboard(.immediately)
                }
            }
            .background(Color.pageBackground)
            .navigationTitle("Breed")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search breeds")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", icon: "cross") { dismiss() }
                        .tint(Color.primary)
                }
            }
        }
        .presentationDetents([.large])
        // The light gray of other sheets with forms, behind the header and search bar too.
        .presentationBackground(Color.pageBackground)
    }

    private var list: some View {
        // Dividers run edge to edge; the rows carry their own side padding.
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(Array(results.enumerated()), id: \.element) { index, breed in
                if index > 0 { Hairline() }
                row(breed)
            }
        }
        .boubaFeedback(.boubaSelect, trigger: selected)
        // 4pt above the first row and below the last, tighter than other row cards.
        .padding(.vertical, 4)
        .card(padding: 0)
        // The search bar's width, close under it.
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    private func row(_ breed: String) -> some View {
        let isSelected = breed == selected
        return Button {
            // Picks in one tap, holding a moment so the check is seen before the sheet closes.
            guard !closing else { return }
            selected = breed
            closing = true
            Task {
                try? await Task.sleep(for: .milliseconds(350))
                pick(breed)
            }
        } label: {
            HStack(spacing: 8) {
                Text(breed).font(.bouba(.body, .semibold))
                Spacer(minLength: 8)
                if isSelected {
                    Image("check-circle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.boubaOrange)
                }
            }
            // Tall enough for the check circle, so the selected row is no taller than the rest.
            .frame(minHeight: 28)
            .padding(.vertical, 13)
            .padding(.horizontal, 18)
            .foregroundStyle(Color.primary)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image("question-circle")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Color.textTertiary)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("Can't find this breed")
                    .font(.bouba(.title3))
                Text("Add your own?")
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }
            .multilineTextAlignment(.center)

            // Adds and closes in one tap: what was typed is the answer.
            PrimaryButton(title: "Add breed", size: .regular, tint: Color(.systemGray5), foreground: .primary) {
                pick(trimmedQuery)
            }
        }
        .padding(.horizontal, 24)
    }

    private func pick(_ breed: String) {
        onPick(breed)
        dismiss()
    }
}

// MARK: - Breeds

/// Common breeds offered in `BreedSheet`, by species. Anything else can be typed in.
enum Breeds {
    static func list(for species: Species) -> [String] {
        switch species {
        case .dog: dogs
        case .cat: cats
        default: others
        }
    }

    static let dogs = [
        "Mixed breed", "Australian Shepherd", "Beagle", "Bernese Mountain Dog", "Bichon Frise", "Border Collie",
        "Boston Terrier", "Boxer", "Bulldog", "Cavalier King Charles Spaniel", "Chihuahua", "Cocker Spaniel",
        "Corgi", "Dachshund", "Doberman", "French Bulldog", "German Shepherd", "Golden Retriever", "Goldendoodle",
        "Great Dane", "Havanese", "Husky", "Jack Russell Terrier", "Labradoodle", "Labrador Retriever", "Maltese",
        "Miniature Schnauzer", "Pit Bull", "Pomeranian", "Poodle", "Pug", "Rottweiler", "Shiba Inu", "Shih Tzu",
        "Vizsla", "Yorkshire Terrier",
    ]

    static let cats = [
        "Mixed breed", "Abyssinian", "American Shorthair", "Bengal", "Birman", "British Shorthair",
        "Devon Rex", "Domestic Longhair", "Domestic Shorthair", "Exotic Shorthair", "Maine Coon", "Norwegian Forest Cat",
        "Persian", "Ragdoll", "Russian Blue", "Scottish Fold", "Siamese", "Sphynx", "Tabby", "Tuxedo",
    ]

    static let others = [
        "Rabbit", "Guinea pig", "Hamster", "Ferret", "Rat", "Budgie", "Cockatiel", "Parrot", "Canary",
        "Bearded dragon", "Leopard gecko", "Tortoise", "Turtle", "Snake", "Goldfish", "Betta fish", "Horse", "Chicken",
    ]
}
