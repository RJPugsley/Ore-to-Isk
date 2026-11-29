import Foundation

// Several characters (alts) – see claude/multi-character-plan.md.
// One login per character in the Keychain (EveAuth), one shared history database (rows keyed by
// character_id), a list of characters here, and settings that belong to each character.

/// One character this app is logged in to (or was – its login can expire and be renewed).
struct RosterCharacter: Codable, Hashable, Identifiable {
    let id: Int
    var name: String
}

/// The characters the app knows, which one is main (the app always opens on it) and which one is
/// chosen. Kept in UserDefaults, so it can be read from any thread or actor.
enum Roster {
    static let listKey = "characters.list"
    static let mainKey = "characters.main"
    static let currentKey = "characters.current"

    static var all: [RosterCharacter] {
        guard let data = UserDefaults.standard.data(forKey: listKey),
              let list = try? JSONDecoder().decode([RosterCharacter].self, from: data) else { return [] }
        return list
    }

    private static func save(_ list: [RosterCharacter]) {
        if let data = try? JSONEncoder().encode(list) { UserDefaults.standard.set(data, forKey: listKey) }
    }

    static var main: Int? {
        get { storedID(mainKey) }
        set { setStoredID(newValue, mainKey) }
    }

    static var current: Int? {
        get { storedID(currentKey) }
        set { setStoredID(newValue, currentKey) }
    }

    private static func storedID(_ key: String) -> Int? {
        let value = UserDefaults.standard.integer(forKey: key)
        return value == 0 ? nil : value
    }

    private static func setStoredID(_ value: Int?, _ key: String) {
        if let value { UserDefaults.standard.set(value, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
    }

    static func name(_ id: Int) -> String? { all.first { $0.id == id }?.name }

    static func contains(_ id: Int) -> Bool { all.contains { $0.id == id } }

    /// Adds a character (or updates its name). True when it's new. The first character becomes main.
    @discardableResult
    static func add(id: Int, name: String) -> Bool {
        var list = all
        if let index = list.firstIndex(where: { $0.id == id }) {
            if list[index].name != name {
                list[index].name = name
                save(list)
            }
            return false
        }
        list.append(RosterCharacter(id: id, name: name))
        save(list)
        if main == nil { main = id }
        return true
    }

    /// Takes a character off the list. If it was main or chosen, those are cleared – the caller picks new ones.
    static func remove(_ id: Int) {
        save(all.filter { $0.id != id })
        if main == id { main = nil }
        if current == id { current = nil }
    }

    /// Start Fresh / log out of everything.
    static func clear() {
        let d = UserDefaults.standard
        d.removeObject(forKey: listKey)
        d.removeObject(forKey: mainKey)
        d.removeObject(forKey: currentKey)
    }
}

/// Which character ESI calls are made as: the chosen one, except inside
/// `CharacterScope.$acting.withValue(id) { … }` – used to sync every character's history in the
/// background without switching the window.
enum CharacterScope {
    @TaskLocal static var acting: Int? = nil

    static var active: Int? { acting ?? Roster.current }

    /// Runs `work` as each character that has a login, one after another.
    static func forEachCharacter(_ work: @Sendable () async -> Void) async {
        for character in Roster.all where LoginStore.shared.hasLogin(character.id) {
            await $acting.withValue(character.id) { await work() }
        }
    }
}

/// Settings that belong to each character (they depend on its skills or where it lives) –
/// agreed 21 Nov: refinery + yields, build location / structure / rigs / facility tax, stock location.
/// Everything else (hubs, price checks, history range, route settings…) is shared.
///
/// Pages keep reading the usual keys ("live"). Switching characters stores the old character's values
/// under "char.<id>.<key>" and brings the new character's in; a character with nothing stored gets
/// the app's neutral defaults (a new alt starts blank).
enum CharacterSettings {
    static let keys: [String] = [
        "build.systemId", "build.systemName", "build.structure", "build.rigME", "build.rigTE",
        "build.facilityTax", "build.stockLocationId", "build.stockLocationName",
        "refinery.locationId", "refinery.locationName", "refinery.oreYield", "refinery.oreYieldSkill",
        "refinery.iceYield", "refinery.tax",
        "buyback.enabled", "buyback.percent", "buyback.hub",   // corp buyback (22 Nov) – each character's corp
        "route.autopilot", "route.penalty", "route.avoidPodKills",   // in-game autopilot (29 Nov) – set per character in EVE
    ]

    static func storedKey(_ id: Int, _ key: String) -> String { "char.\(id).\(key)" }

    /// Live values → this character's store.
    static func store(for id: Int) {
        for key in keys { copy(from: key, to: storedKey(id, key)) }
    }

    /// This character's store → live (missing values are removed, so the defaults apply).
    static func load(for id: Int) {
        for key in keys { copy(from: storedKey(id, key), to: key) }
    }

    /// Keeps `from`'s live settings and brings in `to`'s.
    static func swap(from: Int?, to: Int) {
        if let from { store(for: from) }
        load(for: to)
    }

    /// A removed character's stored settings.
    static func forget(_ id: Int) {
        for key in keys { UserDefaults.standard.removeObject(forKey: storedKey(id, key)) }
    }

    private static func copy(from: String, to: String) {
        let d = UserDefaults.standard
        if let value = d.object(forKey: from) { d.set(value, forKey: to) } else { d.removeObject(forKey: to) }
    }
}
