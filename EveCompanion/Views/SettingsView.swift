import SwiftUI

/// App-wide settings – characters and logins, confirmations, Start Fresh – as Form sections.
/// Shown at the bottom of the Settings panel (SettingsPanel.swift); there is no separate Settings window.
struct AppSettingsSections: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        Group {
            Section {
                ForEach(appState.characters) { character in
                    HStack(spacing: 8) {
                        CharacterPortrait(id: character.id, size: 28)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(character.name)
                                .fontWeight(character.id == appState.activeCharacterID ? .semibold : .regular)
                                .lineLimit(1)
                            Text(status(character))
                                .font(.caption)
                                .foregroundStyle(EveAuth.hasLogin(character.id) ? Color.secondary : Color.orange)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 4)
                        Menu {
                            if character.id != appState.activeCharacterID {
                                Button("Switch To") { appState.switchTo(character.id) }
                            }
                            if character.id != appState.mainCharacterID {
                                Button("Make Main") { appState.setMain(character.id) }
                            }
                            Divider()
                            Button("Remove…") { appState.removeCharacter(character.id) }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                        .menuStyle(.button)
                        .buttonStyle(.borderless)
                        .menuIndicator(.hidden)
                        .fixedSize()
                        .help("Switch to, make main or remove \(character.name)")
                    }
                }
                if appState.characters.isEmpty {
                    Text("Not logged in").foregroundStyle(.secondary)
                }
                Button(appState.characters.isEmpty ? "Log In with EVE Online…" : "Add Character…") {
                    if appState.characters.isEmpty { appState.openLogin() } else { appState.addCharacter() }
                }
                LabeledContent("EVE application") {
                    Text(credentialsLabel)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                        .textSelection(.enabled)
                }
            } header: {
                Text("Characters · all characters")
            } footer: {
                Text("You log in on EVE Online's own page – the app never sees your password. Each character's login is kept in your Mac's Keychain (\"\(Keychain.service)\"), for your macOS user only. The app always opens on your main. Removing a character deletes everything the app saved for them.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button("Ask Before Deleting Again") {
                    Confirm.resetAll()
                    ActivityCenter.shared.flash("Deletes will ask first again ✓")
                }
            } header: {
                Text("Confirmations")
            } footer: {
                Text("Brings back every \"Are you sure?\" you turned off with \"Don't ask again\".")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button("Start Fresh…") {
                    Task { await FirstRun.startFresh(appState) }
                }
            } header: {
                Text("Start Fresh")
            } footer: {
                Text("Logs out, forgets every setting and puts the app's data aside, then quits – the next launch is like a brand-new download. Your old data is kept in a folder next to it.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func status(_ character: RosterCharacter) -> String {
        var parts: [String] = []
        if character.id == appState.mainCharacterID { parts.append("Main") }
        if character.id == appState.activeCharacterID { parts.append("Showing now") }
        if !EveAuth.hasLogin(character.id) { parts.append("Login ran out – switch to them and log in again") }
        return parts.isEmpty ? "Alt" : parts.joined(separator: " · ")
    }

    private var credentialsLabel: String {
        do {
            _ = try EveCredentials.load()
            return "Built in (EVE: Ore to ISK)"
        } catch {
            return error.localizedDescription
        }
    }
}
