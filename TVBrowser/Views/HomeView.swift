import SwiftUI

struct HomeView: View {
    let quickLinks: [QuickLink]
    let favorites: [FavoriteItem]
    let history: [HistoryItem]
    var focusedField: FocusState<BrowserFocusField?>.Binding
    let onOpenQuickLink: (QuickLink) -> Void
    let onOpenFavorite: (FavoriteItem) -> Void
    let onOpenHistory: (HistoryItem) -> Void
    let onOpenLocalMockPage: () -> Void
    let onClearHistory: () -> Void

    private var quickLinkColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 360, maximum: 430), spacing: 24, alignment: .top)]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 34) {
                SectionHeaderView(
                    title: "Quick Links",
                    subtitle: "Jump to popular sites"
                )

                LazyVGrid(columns: quickLinkColumns, alignment: .leading, spacing: 22) {
                    ForEach(Array(quickLinks.enumerated()), id: \.offset) { index, link in
                        Button(action: { onOpenQuickLink(link) }) {
                            QuickLinkCard(
                                title: link.title,
                                subtitle: link.urlString
                            )
                        }
                        .buttonStyle(.plain)
                        .focused(focusedField, equals: .homeQuickLink(index))
                        .focusable(true)
                        .accessibilityIdentifier("home.quick.\(link.title.lowercased())")
                    }

                    Button(action: onOpenLocalMockPage) {
                        QuickLinkCard(
                            title: "Local Test Page",
                            subtitle: "Offline companion smoke test",
                            highlighted: true
                        )
                    }
                    .buttonStyle(.plain)
                    .focused(focusedField, equals: .homeLocalTest)
                    .focusable(true)
                    .accessibilityIdentifier("home.quick.local-test")
                }
                .focusSection()
                .padding(18)
                .nebulaPanelSurface(cornerRadius: 28)

                SectionHeaderView(title: "Favorites")
                if favorites.isEmpty {
                    placeholder("No favorites yet. Open a page and use Page Actions to save one.")
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(Array(favorites.prefix(12).enumerated()), id: \.element.id) { index, item in
                                Button(action: { onOpenFavorite(item) }) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(item.title)
                                            .font(.system(size: 24, weight: .semibold))
                                            .foregroundStyle(NebulaTokens.textPrimary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.85)
                                            .truncationMode(.tail)
                                        Text(item.urlString)
                                            .font(.system(size: 17))
                                            .foregroundStyle(NebulaTokens.textSecondary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.85)
                                            .truncationMode(.tail)
                                    }
                                    .frame(width: 360, alignment: .leading)
                                }
                                .buttonStyle(.plain)
                                .focused(focusedField, equals: .homeFavorite(index))
                                .focusable(true)
                                .tvChrome()
                                .accessibilityIdentifier("home.favorite.\(item.id.uuidString)")
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .focusSection()
                }

                HStack {
                    SectionHeaderView(title: "Recent History")
                    Spacer()
                    Button(action: onClearHistory) {
                        Label("Clear", systemImage: "trash")
                            .font(.system(size: 20, weight: .semibold))
                    }
                    .buttonStyle(.plain)
                    .focused(focusedField, equals: .homeClearHistory)
                    .focusable(true)
                    .tvChrome()
                    .accessibilityIdentifier("home.history.clear")
                }

                if history.isEmpty {
                    placeholder("History appears here after you browse a page.")
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(history.prefix(10).enumerated()), id: \.element.id) { index, item in
                            Button(action: { onOpenHistory(item) }) {
                                HStack(spacing: 14) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .foregroundStyle(NebulaTokens.accentSoft)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.title)
                                            .font(.system(size: 24, weight: .semibold))
                                            .foregroundStyle(NebulaTokens.textPrimary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.85)
                                            .truncationMode(.tail)
                                        Text(item.urlString)
                                            .font(.system(size: 17))
                                            .foregroundStyle(NebulaTokens.textSecondary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.85)
                                            .truncationMode(.tail)
                                    }
                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)
                            .focused(focusedField, equals: .homeHistory(index))
                            .focusable(true)
                            .tvChrome()
                            .accessibilityIdentifier("home.history.\(item.id.uuidString)")
                        }
                    }
                    .focusSection()
                }
            }
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func placeholder(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(NebulaTokens.textSecondary)
            .padding(.vertical, 8)
    }
}

struct SectionHeaderView: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(NebulaTokens.textPrimary)

            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(NebulaTokens.textSecondary)
            }
        }
    }
}

struct QuickLinkCard: View {
    @Environment(\.isFocused) private var isFocused
    let title: String
    let subtitle: String
    var highlighted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(title)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(NebulaTokens.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .truncationMode(.tail)

                    Text(subtitle)
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(NebulaTokens.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .truncationMode(.tail)
                }

                Spacer(minLength: 10)

                Image("NebulaBrowser")
                    .renderingMode(.original)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, minHeight: 190, alignment: .leading)
        .background(
            Image("NebulaQuickLinkCard")
                .resizable()
                .scaledToFill()
                .opacity(0.92)
        )
        .overlay(
            RoundedRectangle(cornerRadius: NebulaTokens.quickLinkCornerRadius, style: .continuous)
                .strokeBorder(
                    isFocused ? NebulaTokens.accent.opacity(0.95) : (highlighted ? NebulaTokens.accentSoft.opacity(0.88) : NebulaTokens.stroke.opacity(0.75)),
                    lineWidth: isFocused ? 3.0 : (highlighted ? 2.4 : 1.1)
                )
        )
        .overlay {
            if isFocused {
                Image("NebulaFocusGlow")
                    .resizable()
                    .scaledToFit()
                    .padding(-26)
                    .opacity(0.9)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: NebulaTokens.quickLinkCornerRadius, style: .continuous))
        .scaleEffect(isFocused ? 1.04 : 1.0)
        .animation(.easeOut(duration: 0.18), value: isFocused)
    }
}
