import SwiftUI

enum NebulaTokens {
    static let backgroundTop = Color(red: 8.0 / 255.0, green: 16.0 / 255.0, blue: 24.0 / 255.0)
    static let backgroundBottom = Color(red: 3.0 / 255.0, green: 7.0 / 255.0, blue: 13.0 / 255.0)
    static let panel = Color(red: 23.0 / 255.0, green: 33.0 / 255.0, blue: 48.0 / 255.0)
    static let panelDark = Color(red: 14.0 / 255.0, green: 21.0 / 255.0, blue: 32.0 / 255.0)
    static let accent = Color(red: 86.0 / 255.0, green: 194.0 / 255.0, blue: 1.0)
    static let accentSoft = Color(red: 139.0 / 255.0, green: 228.0 / 255.0, blue: 1.0)
    static let textPrimary = Color(red: 246.0 / 255.0, green: 250.0 / 255.0, blue: 1.0)
    static let textSecondary = Color(red: 169.0 / 255.0, green: 183.0 / 255.0, blue: 204.0 / 255.0)
    static let stroke = Color(red: 52.0 / 255.0, green: 72.0 / 255.0, blue: 98.0 / 255.0)

    static let toolbarButtonHeight: CGFloat = 78
    static let toolbarButtonMinWidth: CGFloat = 156
    static let quickLinkCornerRadius: CGFloat = 30
    static let pageMaxWidth: CGFloat = 1860
    static let contentHorizontalPadding: CGFloat = 56
}

struct TVChromeModifier: ViewModifier {
    @Environment(\.isFocused) private var isFocused
    var selected: Bool = false

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(backgroundColor)
                    Image("NebulaButtonTile")
                        .resizable()
                        .scaledToFill()
                        .opacity(0.32)
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: isFocused ? 3.5 : 1.25)
            )
            .overlay {
                if isFocused {
                    Image("NebulaFocusGlow")
                        .resizable()
                        .scaledToFit()
                        .padding(-28)
                        .allowsHitTesting(false)
                        .opacity(0.95)
                }
            }
            .shadow(color: isFocused ? NebulaTokens.accent.opacity(0.35) : .clear, radius: 16)
            .scaleEffect(isFocused ? 1.06 : 1.0)
            .animation(.easeOut(duration: 0.18), value: isFocused)
            .animation(.easeOut(duration: 0.18), value: selected)
    }

    private var backgroundColor: Color {
        if isFocused {
            return NebulaTokens.accent.opacity(0.26)
        }
        if selected {
            return NebulaTokens.accentSoft.opacity(0.24)
        }
        return NebulaTokens.panelDark.opacity(0.94)
    }

    private var borderColor: Color {
        if isFocused {
            return NebulaTokens.accent.opacity(0.95)
        }
        if selected {
            return NebulaTokens.accentSoft.opacity(0.7)
        }
        return NebulaTokens.stroke.opacity(0.8)
    }
}

extension View {
    func tvChrome(selected: Bool = false) -> some View {
        modifier(TVChromeModifier(selected: selected))
    }

    func nebulaPanelSurface(cornerRadius: CGFloat = 22) -> some View {
        background(
            ZStack {
                Image("NebulaPanelGlass")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.28)
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(NebulaTokens.panelDark.opacity(0.94))
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(NebulaTokens.stroke.opacity(0.78), lineWidth: 1.2)
        )
    }
}
