import SwiftUI
import CoreImage.CIFilterBuiltins
#if canImport(UIKit)
import UIKit
#endif

struct CompanionSurfaceView: View {
    @ObservedObject var store: BrowserStore
    var focusedField: FocusState<BrowserFocusField?>.Binding
    private let context = CIContext()

    var body: some View {
        ZStack {
            surfaceBackground

            switch store.surfaceMode {
            case .welcome:
                welcomeBody
            case .handoff:
                handoffBody
            case .offline:
                offlineBody
            }
        }
        .frame(maxWidth: .infinity, minHeight: 620, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(
                    focusedField.wrappedValue == .companionSurface ? NebulaTokens.accent : NebulaTokens.stroke.opacity(0.8),
                    lineWidth: focusedField.wrappedValue == .companionSurface ? 3 : 1.2
                )
        )
        .shadow(color: focusedField.wrappedValue == .companionSurface ? NebulaTokens.accent.opacity(0.25) : .clear, radius: 18)
        .scaleEffect(focusedField.wrappedValue == .companionSurface ? 1.015 : 1.0)
        .animation(.easeOut(duration: 0.18), value: focusedField.wrappedValue)
        .focused(focusedField, equals: .companionSurface)
        .focusable(true)
        .focusSection()
        .accessibilityIdentifier("companion.surface")
    }

    private var surfaceBackground: some View {
        ZStack {
            Image("NebulaPanelGlass")
                .resizable()
                .scaledToFill()
                .opacity(0.5)
            LinearGradient(
                colors: [NebulaTokens.panelDark.opacity(0.94), NebulaTokens.panel.opacity(0.88)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var welcomeBody: some View {
        VStack(spacing: 18) {
            Image("NebulaBrowser")
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)
            Text("TV Web Companion")
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(NebulaTokens.textPrimary)
            Text("Enter a URL or search query, then continue on iPhone, iPad, or Mac using the handoff panel.")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(NebulaTokens.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 880)
        }
        .padding(40)
    }

    private var handoffBody: some View {
        HStack(spacing: 32) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Continue on Another Device")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(NebulaTokens.textPrimary)
                Text("Scan this QR code or copy the link from Page Actions.")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(NebulaTokens.textSecondary)
                Text(store.handoffURLString.isEmpty ? "No URL selected yet." : store.handoffURLString)
                    .font(.system(size: 20, weight: .semibold, design: .monospaced))
                    .foregroundStyle(NebulaTokens.textPrimary)
                    .lineLimit(3)
                    .truncationMode(.middle)
                    .padding(14)
                    .frame(maxWidth: 800, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.black.opacity(0.3)))
            }

            qrBlock
        }
        .padding(.horizontal, 44)
    }

    private var qrBlock: some View {
        VStack(spacing: 12) {
            if let qrImage {
                qrImage
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
                    .frame(width: 260, height: 260)
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white))
            } else {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 292, height: 292)
                    .overlay(Text("QR unavailable").foregroundStyle(NebulaTokens.textSecondary))
            }

            Text("Handoff QR")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(NebulaTokens.textPrimary)
        }
    }

    private var offlineBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(store.offlineContent?.title ?? "Offline Content")
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(NebulaTokens.textPrimary)
            Text(store.offlineContent?.subtitle ?? "")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(NebulaTokens.textSecondary)
            Text(store.offlineContent?.body ?? "")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(NebulaTokens.textPrimary.opacity(0.95))
                .lineSpacing(4)
                .frame(maxWidth: 980, alignment: .leading)
        }
        .padding(44)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var qrImage: Image? {
#if canImport(UIKit)
        guard let image = createQRImage(from: store.handoffURLString) else { return nil }
        return Image(uiImage: image)
#else
        return nil
#endif
    }

    private func createQRImage(from text: String) -> UIImage? {
        guard !text.isEmpty else { return nil }
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        guard let outputImage = filter.outputImage else { return nil }
        let transformed = outputImage.transformed(by: CGAffineTransform(scaleX: 12, y: 12))
        guard let cgImage = context.createCGImage(transformed, from: transformed.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
