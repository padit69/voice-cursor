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
        HStack(spacing: 10) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(statusTint)
                    .frame(width: 20)
            }

            Spacer()

            StatusBadge(text: status.displayName, tint: statusTint)

            if status != .allowed {
                Button(actionTitle) {
                    action()
                }
            }
        }
        .font(.system(size: 13))
    }

    private var statusTint: Color {
        switch status {
        case .allowed:
            .green
        case .denied, .restricted:
            .red
        case .notDetermined:
            .orange
        case .unknown:
            .secondary
        }
    }
}
