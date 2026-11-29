import Foundation

/// A corporation buyback (user, 22 Nov 2026): the corp buys anything you hand in at a set percentage of
/// a reference hub's lowest sell price (e.g. 90% of Jita sell) – no sales tax, no broker fee.
/// Set for each character in Build Settings (CharacterSettings). When it's on, "Buyback" is offered as a
/// place to sell on the selling pages and appears in their hub tables; with "Best hub" it competes too.
enum Buyback {
    static let name = "Buyback"
    static let enabledKey = "buyback.enabled"
    static let percentKey = "buyback.percent"
    static let hubKey = "buyback.hub"
    static let defaultPercent = 90.0
    static let defaultHub = "Jita"

    static var enabled: Bool { UserDefaults.standard.bool(forKey: enabledKey) }

    static var percent: Double {
        let value = UserDefaults.standard.object(forKey: percentKey) as? Double ?? defaultPercent
        return min(max(value, 0), 200)
    }

    /// The hub whose lowest sell price the percentage is taken of.
    static var referenceHub: String {
        let hub = UserDefaults.standard.string(forKey: hubKey) ?? ""
        return hub.isEmpty ? defaultHub : hub
    }

    static func isBuyback(_ hubName: String?) -> Bool {
        (hubName ?? "").lowercased() == name.lowercased()
    }

    /// "90% of Jita sell"
    static var label: String { "\(String(format: "%g", percent))% of \(referenceHub) sell" }

    /// The buyback as a "hub": the reference hub's station, system and region (for price history),
    /// under its own name.
    static func hubInfo(reference: JSONDict) -> JSONDict {
        var info = reference
        info["name"] = name
        info["station_name"] = "Corp buyback – \(label)"
        info["buyback"] = true
        return info
    }

    /// What the buyback pays, shaped like an order book: the reference hub's lowest sell × percent,
    /// for any amount (one huge "order" on both sides, so depth prices are that price for any batch).
    static func book(from reference: JSONDict) -> JSONDict {
        guard let lowest = reference.double("sell"), lowest > 0 else { return ["buyback": true] }
        let price = lowest * percent / 100
        let unlimited = 1_000_000_000
        let level: JSONDict = ["p": price, "v": unlimited, "min": 1]
        return [
            "sell": price,
            "buy": price,
            "sell_volume": 0,
            "buy_volume": unlimited,
            "sell_orders": 0,
            "buy_orders": 1,
            "sell_volume_at_best": 0,
            "buy_volume_at_best": unlimited,
            "sell_ladder": [level],
            "buy_ladder": [level],
            "buyback": true,
        ]
    }
}
