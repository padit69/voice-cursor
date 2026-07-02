import AppKit
import SwiftUI

enum SettingsSection: String, CaseIterable, Identifiable {
    case general
    case providers
    case permissions
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general:
            "General"
        case .providers:
            "Providers"
        case .permissions:
            "Permissions"
        case .about:
            "About"
        }
    }

    var systemImage: String {
        switch self {
        case .general:
            "switch.2"
        case .providers:
            "waveform.badge.magnifyingglass"
        case .permissions:
            "lock.shield"
        case .about:
            "info.circle"
        }
    }
}

#Preview("Settings") {
    SettingsWindow()
        .environment(PreviewSupport.environment())
        .frame(width: 760, height: 500)
}

struct SettingsWindow: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var selection: SettingsSection = .general

    var body: some View {
        NavigationSplitView {
            List(SettingsSection.allCases, selection: $selection) { section in
                Label(section.title, systemImage: section.systemImage)
                    .tag(section)
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 180, ideal: 220)
        } detail: {
            Form {
                detail
            }
            .formStyle(.grouped)
            .scrollContentBackground(.visible)
            .navigationTitle(selection.title)
        }
        .frame(minWidth: 820, minHeight: 560)
        .onAppear {
            environment.showDockIconForUserWindow()
        }
        .onDisappear {
            environment.hideDockIconIfNoUserWindow()
        }
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case .general:
            GeneralSettingsView()
        case .providers:
            ProvidersSettingsView()
        case .permissions:
            PermissionsSettingsView()
        case .about:
            AboutSettingsView()
        }
    }
}

struct SettingsSectionHeader: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
    }
}

struct SettingsSectionFooter: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 11))
            .foregroundStyle(.secondary)
    }
}

extension View {
    func settingsSectionHeader() -> some View {
        modifier(SettingsSectionHeader())
    }

    func settingsSectionFooter() -> some View {
        modifier(SettingsSectionFooter())
    }
}

struct SettingsValueText: View {
    let text: String

    var body: some View {
        Text(text)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .truncationMode(.middle)
    }
}

struct SettingsHint: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
