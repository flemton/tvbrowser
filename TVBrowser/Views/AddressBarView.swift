import SwiftUI

struct AddressBarView: View {
    @Binding var inputText: String
    var focusedField: FocusState<BrowserFocusField?>.Binding
    let onSubmit: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            TextField("Enter URL or search", text: $inputText)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(NebulaTokens.textPrimary)
                .padding(.horizontal, 22)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(focusedField.wrappedValue == .addressField ? NebulaTokens.accent.opacity(0.2) : NebulaTokens.panelDark.opacity(0.9))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            focusedField.wrappedValue == .addressField ? NebulaTokens.accent.opacity(0.95) : NebulaTokens.stroke.opacity(0.7),
                            lineWidth: focusedField.wrappedValue == .addressField ? 4 : 1
                        )
                )
                .shadow(color: focusedField.wrappedValue == .addressField ? NebulaTokens.accent.opacity(0.24) : .clear, radius: 10)
                .scaleEffect(focusedField.wrappedValue == .addressField ? 1.015 : 1.0)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .submitLabel(.go)
                .onSubmit(onSubmit)
                .focused(focusedField, equals: .addressField)
                .focusable(true)
                .accessibilityIdentifier("address.field")

            Button(action: onSubmit) {
                HStack(spacing: 10) {
                    Image("NebulaGo")
                        .renderingMode(.original)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                    Text("Go")
                        .font(.system(size: 26, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                }
            }
            .buttonStyle(.plain)
            .focused(focusedField, equals: .addressGoButton)
            .focusable(true)
            .tvChrome()
            .accessibilityIdentifier("address.go")
        }
        .focusSection()
        .animation(.easeOut(duration: 0.18), value: focusedField.wrappedValue)
    }
}
