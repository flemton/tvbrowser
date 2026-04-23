import SwiftUI

struct BrowserToolbarView: View {
    @ObservedObject var store: BrowserStore
    var focusedField: FocusState<BrowserFocusField?>.Binding
    let onFocusAddressBar: () -> Void
    let onLongPressHome: () -> Void

    @State private var didTriggerHomeLongPress = false

    var body: some View {
        AdaptiveToolbarView {
            BrowserToolbarButton(
                title: "Back",
                iconAsset: "NebulaBack",
                minWidth: 136,
                focus: .backButton,
                isEnabled: store.canGoBack,
                identifier: "toolbar.back",
                focusedField: focusedField,
                action: store.goBack
            )

            BrowserToolbarButton(
                title: "Forward",
                iconAsset: "NebulaForward",
                minWidth: 136,
                focus: .forwardButton,
                isEnabled: store.canGoForward,
                identifier: "toolbar.forward",
                focusedField: focusedField,
                action: store.goForward
            )

            BrowserToolbarButton(
                title: "Refresh",
                iconAsset: "NebulaRefresh",
                minWidth: NebulaTokens.toolbarButtonMinWidth,
                focus: .refreshButton,
                isEnabled: true,
                identifier: "toolbar.refresh",
                focusedField: focusedField,
                action: store.refresh
            )
            .onLongPressGesture(minimumDuration: 0.75) {
                // Long-press refresh keeps parity with "hard refresh" expectations.
                store.refresh()
            }

            BrowserToolbarButton(
                title: "Home",
                iconAsset: "NebulaHome",
                minWidth: NebulaTokens.toolbarButtonMinWidth,
                focus: .homeButton,
                isEnabled: true,
                identifier: "toolbar.home",
                focusedField: focusedField
            ) {
                if didTriggerHomeLongPress {
                    didTriggerHomeLongPress = false
                } else {
                    store.goHome()
                }
            }
            .onLongPressGesture(minimumDuration: 0.75) {
                didTriggerHomeLongPress = true
                onLongPressHome()
            }

            BrowserToolbarButton(
                title: "Address",
                iconAsset: "NebulaAddress",
                minWidth: NebulaTokens.toolbarButtonMinWidth,
                focus: .focusAddressButton,
                isEnabled: true,
                identifier: "toolbar.focus-address",
                focusedField: focusedField,
                action: onFocusAddressBar
            )

            BrowserToolbarButton(
                title: "History",
                iconAsset: "NebulaHistory",
                minWidth: NebulaTokens.toolbarButtonMinWidth,
                focus: .historyButton,
                isEnabled: true,
                identifier: "toolbar.history",
                focusedField: focusedField,
                action: store.presentHistoryScreen
            )

            BrowserToolbarButton(
                title: "Favorites",
                iconAsset: "NebulaFavorites",
                minWidth: NebulaTokens.toolbarButtonMinWidth,
                focus: .favoritesButton,
                isEnabled: true,
                identifier: "toolbar.favorites",
                focusedField: focusedField,
                action: store.presentFavoritesScreen
            )

            BrowserToolbarButton(
                title: "Actions",
                iconAsset: "NebulaActions",
                minWidth: NebulaTokens.toolbarButtonMinWidth,
                focus: .pageActionsButton,
                isEnabled: true,
                identifier: "toolbar.actions",
                focusedField: focusedField,
                action: store.presentPageActions
            )
        }
    }
}

struct AdaptiveToolbarView<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 18) {
                content
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .focusSection()
        }
    }
}

struct BrowserToolbarButton: View {
    let title: String
    let iconAsset: String
    let minWidth: CGFloat
    var minHeight: CGFloat = NebulaTokens.toolbarButtonHeight
    let focus: BrowserFocusField
    let isEnabled: Bool
    let identifier: String
    var focusedField: FocusState<BrowserFocusField?>.Binding
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label {
                Text(title)
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(NebulaTokens.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .truncationMode(.tail)
            } icon: {
                Image(iconAsset)
                    .renderingMode(.original)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
            }
            .labelStyle(.titleAndIcon)
            .frame(maxWidth: .infinity, minHeight: minHeight - 20, alignment: .leading)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .focused(focusedField, equals: focus)
        .focusable(true)
        .frame(minWidth: minWidth, minHeight: minHeight, alignment: .leading)
        .tvChrome()
        .accessibilityIdentifier(identifier)
        .opacity(isEnabled ? 1.0 : 0.45)
    }
}
