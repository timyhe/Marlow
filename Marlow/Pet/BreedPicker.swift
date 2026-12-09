import SwiftUI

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

    private var results: [String] { Breeds.matching(trimmedQuery, for: species) }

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
            .navigationTitle("Select breed")
            .navigationBarTitleDisplayMode(.inline)
            // In the bottom toolbar on iPhone, by the thumb, under the list.
            .searchable(text: $query, placement: .toolbar, prompt: "Search breeds")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", icon: "cross") { dismiss() }
                        .tint(Color.primary)
                }
            }
        }
        .presentationDetents([.large])
        // The light gray of other sheets with forms, behind the header too.
        .presentationBackground(Color.pageBackground)
    }

    private var list: some View {
        BreedList(breeds: results, selected: selected) { breed in
            // Picks in one tap, holding a moment so the check is seen before the sheet closes.
            guard !closing else { return }
            selected = breed
            closing = true
            Task {
                try? await Task.sleep(for: .milliseconds(350))
                pick(breed)
            }
        }
        // The search bar's width, under the title.
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var emptyState: some View {
        // Adds and closes in one tap: what was typed is the answer.
        BreedEmptyState { pick(trimmedQuery) }
            .padding(.horizontal, 24)
    }

    private func pick(_ breed: String) {
        onPick(breed)
        dismiss()
    }
}

// MARK: - Shared pieces

/// Breeds as rows in one card, hairlines edge to edge between them, with a check circle on the selected one.
/// In the breed sheet and on the breed step of adding a pet.
struct BreedList: View {
    let breeds: [String]
    let selected: String
    var onTap: (String) -> Void

    var body: some View {
        // Dividers run edge to edge; the rows carry their own side padding.
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(Array(breeds.enumerated()), id: \.element) { index, breed in
                if index > 0 { Hairline() }
                row(breed)
            }
        }
        .marlowFeedback(.marlowSelect, trigger: selected)
        // 4pt above the first row and below the last, tighter than other row cards.
        .padding(.vertical, 4)
        .card(padding: 0)
    }

    private func row(_ breed: String) -> some View {
        let isSelected = breed == selected
        return Button {
            onTap(breed)
        } label: {
            HStack(spacing: 8) {
                Text(breed).font(.marlow(.body, .semibold))
                Spacer(minLength: 8)
                if isSelected {
                    Image("check-circle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.marlowOrange)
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
}

/// When a search finds no breed: a question mark, "Can't find this breed", and a gray Add breed button
/// that takes what was typed.
struct BreedEmptyState: View {
    var onAdd: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image("question-circle")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Color.textTertiary)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("Can't find this breed")
                    .font(.marlow(.title3))
                Text("Add your own?")
                    .font(.marlowSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }
            .multilineTextAlignment(.center)

            PrimaryButton(title: "Add breed", size: .regular, tint: Color(.systemGray5), foreground: .primary, action: onAdd)
        }
    }
}

// MARK: - Breeds

/// Common breeds offered in `BreedSheet`, by species. Anything else can be typed in.
enum Breeds {
    /// The breeds for the species whose names contain the search, or all of them for an empty search.
    static func matching(_ query: String, for species: Species) -> [String] {
        let all = list(for: species)
        guard !query.isEmpty else { return all }
        return all.filter { $0.localizedStandardContains(query) }
    }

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
