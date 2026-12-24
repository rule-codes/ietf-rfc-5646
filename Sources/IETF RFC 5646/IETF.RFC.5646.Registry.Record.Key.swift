extension IETF.RFC.`5646`.Registry.Record {

    @frozen public enum Key: Hashable, Sendable {
        case subtag(IETF.RFC.`5646`.Registry.Subtags)
        case tag(IETF.RFC.`5646`.Tag)
    }
}

extension IETF.RFC.`5646`.Registry.Record.Key {

    func cased(for kind: IETF.RFC.`5646`.Registry.Kind) throws(IETF.RFC.`5646`.Registry.Error) -> Self {
        switch self {
        case .tag(let tag):
            guard kind == .grandfathered || kind == .redundant else {
                throw IETF.RFC.`5646`.Registry.Error.disallowedField("Tag", kind)
            }
            guard (tag.grandfathered != nil) == (kind == .grandfathered) else {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Tag", body: tag.value)
            }
            return self

        case .subtag(let subtags):
            guard kind != .grandfathered, kind != .redundant else {
                throw IETF.RFC.`5646`.Registry.Error.disallowedField("Subtag", kind)
            }
            guard Self.isForm(subtags.first, of: kind), Self.isForm(subtags.last, of: kind) else {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Subtag", body: subtags.description)
            }
            return .subtag(
                try IETF.RFC.`5646`.Registry.Subtags(
                    first: Self.cased(subtags.first, for: kind),
                    last: Self.cased(subtags.last, for: kind)
                )
            )
        }
    }

    private static func isForm(_ subtag: String, of kind: IETF.RFC.`5646`.Registry.Kind) -> Bool {
        let count = subtag.utf8.count
        let isAlphabetic = IETF.RFC.`5646`.Registry.Subtags.isAlphabetic(subtag)
        switch kind {
        case .language: return isAlphabetic && (2...8).contains(count)
        case .extlang: return isAlphabetic && count == 3
        case .script: return isAlphabetic && count == 4

        case .region:
            return isAlphabetic ? count == 2 : count == 3 && IETF.RFC.`5646`.Registry.Subtags.isNumeric(subtag)

        case .variant:
            return (5...8).contains(count)
                || (count == 4 && subtag.utf8.first.map { (0x30...0x39).contains($0) } == true)

        case .grandfathered, .redundant: return false
        }
    }

    private static func cased(_ subtag: String, for kind: IETF.RFC.`5646`.Registry.Kind) -> String {
        switch kind {
        case .script: subtag.prefix(1).uppercased() + subtag.dropFirst().lowercased()
        case .region: subtag.uppercased()
        case .language, .extlang, .variant, .grandfathered, .redundant: subtag.lowercased()
        }
    }
}
