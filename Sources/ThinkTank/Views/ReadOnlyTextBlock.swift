import SwiftUI

/// Reusable read-only text surface for reports, synopses, and merge results.
struct ReadOnlyTextBlock: View {
    let text: String
    var usesMonospacedFont = false
    var minHeight: CGFloat = 200

    var body: some View {
        ScrollView {
            Text(text)
                .font(.system(size: 14, weight: .regular, design: usesMonospacedFont ? .monospaced : .default))
                .foregroundStyle(AppTheme.primaryText)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
        }
        .frame(minHeight: minHeight)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.editorBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.panelBorder, lineWidth: 1)
        )
    }
}
