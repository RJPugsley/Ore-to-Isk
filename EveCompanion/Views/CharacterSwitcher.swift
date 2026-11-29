import SwiftUI

// Several characters (Nov 2026) – the character tab before Pilot | Mine | Build | Sell | Haul.
// Hover it for every character (portrait + name): click one to switch, ★ to make it your main
// (the app always opens on the main), – to remove it, and Add Character at the bottom.

/// A character's EVE portrait in a circle.
struct CharacterPortrait: View {
    let id: Int
    let size: CGFloat

    var body: some View {
        AsyncImage(url: PublicESIClient.portraitURL(characterID: id, size: size > 32 ? 128 : 64)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Image(systemName: "person.crop.circle.fill").resizable().foregroundStyle(.secondary)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

/// The first tab: who you're looking at. Click = their Pilot page; hover = the character menu.
struct CharacterTabButton: View {
    @Environment(AppState.self) private var appState
    /// Closes the page tabs' menus when this one opens (one menu at a time).
    let otherMenus: TabHoverModel
    let openPilot: () -> Void

    @State private var open = false
    @State private var overButton = false
    @State private var overMenu = false

    private var current: RosterCharacter? {
        appState.characters.first { $0.id == appState.activeCharacterID }
    }

    var body: some View {
        Button(action: openPilot) {
            HStack(spacing: 6) {
                if let current {
                    CharacterPortrait(id: current.id, size: 20)
                    Text(current.name).lineLimit(1)
                } else {
                    Image(systemName: "person.crop.circle.badge.plus")
                    Text("Log In")
                }
            }
            .padding(.leading, 4)
            .padding(.trailing, 10)
            .padding(.vertical, 2)
            .foregroundStyle(Color.primary)
            .background(overButton ? Color.secondary.opacity(0.12) : Color.clear, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { inside in
            overButton = inside
            if inside {
                Task {
                    try? await Task.sleep(for: .milliseconds(150))
                    if overButton {
                        otherMenus.close()
                        open = true
                    }
                }
            } else {
                closeSoon()
            }
        }
        .popover(isPresented: $open, arrowEdge: .bottom) {
            menu
                .onHover { inside in
                    overMenu = inside
                    if !inside { closeSoon() }
                }
        }
    }

    private func closeSoon() {
        Task {
            try? await Task.sleep(for: .milliseconds(250))
            if !overButton && !overMenu { open = false }
        }
    }

    private var menu: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Characters")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.top, 2)
            ForEach(appState.characters) { character in
                CharacterMenuRow(character: character,
                                 isCurrent: character.id == appState.activeCharacterID,
                                 isMain: character.id == appState.mainCharacterID,
                                 hasLogin: EveAuth.hasLogin(character.id)) {
                    open = false
                    if EveAuth.hasLogin(character.id) {
                        appState.switchTo(character.id)
                    } else {
                        appState.switchTo(character.id)
                        appState.openLogin()          // its login ran out – log in again
                    }
                } makeMain: {
                    appState.setMain(character.id)
                } remove: {
                    open = false
                    appState.removeCharacter(character.id)
                }
            }
            if appState.characters.isEmpty {
                Text("No characters yet.")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
            }
            Divider().padding(.vertical, 3)
            AddCharacterRow {
                open = false
                appState.addCharacter()
            }
        }
        .padding(6)
        .frame(minWidth: 260, alignment: .leading)
    }
}

private struct CharacterMenuRow: View {
    let character: RosterCharacter
    let isCurrent: Bool
    let isMain: Bool
    let hasLogin: Bool
    let choose: () -> Void
    let makeMain: () -> Void
    let remove: () -> Void

    @State private var hovering = false

    var body: some View {
        HStack(spacing: 8) {
            Button(action: choose) {
                HStack(spacing: 8) {
                    CharacterPortrait(id: character.id, size: 36)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(character.name).fontWeight(isCurrent ? .semibold : .regular)
                        if !hasLogin {
                            Text("Log in again").font(.caption).foregroundStyle(.orange)
                        } else if isMain {
                            Text("Main · the app opens on this character").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer(minLength: 8)
                    if isCurrent {
                        Image(systemName: "checkmark").foregroundStyle(Color.accentColor)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(isCurrent ? "You're looking at \(character.name)" : "Switch to \(character.name)")

            Button(action: makeMain) {
                Image(systemName: isMain ? "star.fill" : "star")
                    .foregroundStyle(isMain ? Color.yellow : Color.secondary)
            }
            .buttonStyle(.plain)
            .disabled(isMain)
            .help(isMain ? "\(character.name) is your main" : "Make \(character.name) your main – the app opens on them")

            Button(action: remove) {
                Image(systemName: "minus.circle").foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .help("Remove \(character.name) and everything the app saved for them…")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(hovering ? Color.accentColor.opacity(0.18) : Color.clear, in: RoundedRectangle(cornerRadius: 5))
        .onHover { hovering = $0 }
    }
}

private struct AddCharacterRow: View {
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Label("Add Character…", systemImage: "person.crop.circle.badge.plus")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(hovering ? Color.accentColor.opacity(0.25) : Color.clear, in: RoundedRectangle(cornerRadius: 5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help("Log in another EVE character (from any of your EVE accounts)")
    }
}

/// Shown after adding a character: its own settings, which start blank (agreed 21 Nov).
struct CharacterSetupView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    let character: RosterCharacter

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                CharacterPortrait(id: character.id, size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Set up \(character.name)").font(.title.bold())
                    Text("\(character.name) starts with the app's plain settings. Tell the app where they build, keep their stock and refine – or skip this and do it later in the Settings panel (⌘,).")
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            BuildSettingsView()
                .environment(appState)
            HStack {
                Spacer()
                Button("Skip") { dismiss() }
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .frame(width: 640, height: 680)
    }
}
