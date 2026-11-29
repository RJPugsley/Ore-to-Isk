import SwiftUI

/// The Settings panel on the right of the main window (29 Nov 2026, user): available on every page,
/// toggled with the toolbar button or ⌘,. Holds every setting – first the ones that belong to the
/// character you're looking at, then the ones shared by all characters, then the app's own.
struct SettingsPanel: View {
    @Environment(AppState.self) private var appState

    // Autopilot – how this character's in-game autopilot is set (per character, see CharacterSettings).
    @AppStorage("route.autopilot") private var autopilot = "secure"
    @AppStorage("route.penalty") private var penalty = 50
    @AppStorage("route.avoidPodKills") private var avoidPodKills = false

    // Shared by all characters.
    @AppStorage(PriceCheckKey.band) private var band = 50
    @AppStorage(PriceCheckKey.lookbackDays) private var lookbackDays = 30
    @AppStorage(PriceCheckKey.batchRuns) private var batchRuns = 10
    @AppStorage(HistoryRange.key) private var rangeDays = HistoryRange.defaultDays
    @AppStorage(AppState.watchNotifyKey) private var watchNotify = true

    private var character: RosterCharacter? {
        appState.characters.first { $0.id == appState.activeCharacterID }
    }

    private func perCharacter(_ title: String) -> String {
        character.map { "\(title) · \($0.name)" } ?? title
    }

    var body: some View {
        Form {
            header

            BuildSettingsSections(showIntro: false)

            autopilotSection

            Section {
                Picker("Flag prices more than", selection: $band) {
                    ForEach([25, 50, 75, 100], id: \.self) { Text("±\($0)% from fair").tag($0) }
                }
                Picker("Fair price from", selection: $lookbackDays) {
                    ForEach([7, 14, 30, 60, 90], id: \.self) { Text("Last \($0) days").tag($0) }
                }
                Picker("Price a batch of", selection: $batchRuns) {
                    ForEach([1, 5, 10, 20, 50, 100], id: \.self) { Text("\($0) run\($0 == 1 ? "" : "s")").tag($0) }
                }
            } header: {
                Text("Price Checks · all characters")
            } footer: {
                Text("Prices are averaged over the best orders for the amount you'd trade, compared with the median of daily sales, and capped when they look inflated. The same as the Price Checks menu on the pages.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                Picker("Time range", selection: $rangeDays) {
                    ForEach(HistoryRange.choices.map { $0.days }, id: \.self) { days in
                        Text(HistoryRange.label(days)).tag(days)
                    }
                }
            } header: {
                Text("History · all characters")
            } footer: {
                Text("Used on every page that shows results over a period (Finances, track record, order results, completed jobs…).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle("Notify me when a watched route or place turns red", isOn: $watchNotify)
            } header: {
                Text("Watch List · all characters")
            } footer: {
                Text("Checked every 15 minutes while the app is open.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            AppSettingsSections()
        }
        .formStyle(.grouped)
    }

    private var header: some View {
        Section {
            if let character {
                HStack(spacing: 10) {
                    CharacterPortrait(id: character.id, size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(character.name).font(.headline)
                        Text(appState.corporationName ?? (character.id == appState.mainCharacterID ? "Main" : "Alt"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Text("Sections marked **· \(character.name)** belong to \(character.name) – each of your characters has their own. Sections marked **· all characters** are shared.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("Not logged in. Log in (Characters, below) to pick your own stations, containers and refinery.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var autopilotSection: some View {
        Section {
            Picker("Route preference", selection: $autopilot) {
                Text("Prefer Shorter").tag("shortest")
                Text("Prefer Safer").tag("secure")
                Text("Prefer Less Secure").tag("insecure")
            }
            if autopilot != "shortest" {
                LabeledContent("Security penalty") {
                    HStack {
                        Slider(value: Binding(get: { Double(penalty) }, set: { penalty = Int($0.rounded()) }), in: 0...100, step: 1)
                            .labelsHidden()
                        Text("\(penalty)").monospacedDigit().frame(width: 28, alignment: .trailing)
                    }
                }
            }
            Toggle("Avoid systems where pod killing has recently occurred", isOn: $avoidPodKills)
        } header: {
            Text(perCharacter("Autopilot"))
        } footer: {
            Text("Set these the same as the Route settings in the game (the A menu). The Route page and Watch List plan with them and check waypoints against them. Security penalty: game default 50.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
