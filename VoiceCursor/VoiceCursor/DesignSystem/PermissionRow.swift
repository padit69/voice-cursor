import SwiftUI

struct PermissionRow: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let status: PermissionStatus
    let actionTitle: String
    let action: () -> Void

    init(
        title: String,
        subtitle: String,
        systemImage: String,
        status: PermissionStatus,
        actionTitle: String = "Request",
        action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.status = status
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .medium))
                .frame(width: 24)
                .foregroundStyle(status == .allowed ? .green : .secondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13))
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(status.displayName)
                .font(.system(size: 11))
                .foregroundStyle(status == .allowed ? .green : .secondary)

            Button(status == .allowed ? "Allowed" : actionTitle) {
                action()
            }
            .disabled(status == .allowed)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(minHeight: 50)
    }
}
