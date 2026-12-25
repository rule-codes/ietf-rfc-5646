extension IETF.RFC.`5646`.Registry {

    @frozen public struct Subtags: Hashable {

        public let first: String

        public let last: String

        public init(first: String, last: String) throws(IETF.RFC.`5646`.Registry.Error) {
            let lower = first.lowercased()
            let upper = last.lowercased()
            let isRange = lower != upper
            guard Self.isSubtag(lower), Self.isSubtag(upper), lower.utf8.count == upper.utf8.count,
                !isRange || (Self.isAlphabetic(lower) && Self.isAlphabetic(upper))
                    || (Self.isNumeric(lower) && Self.isNumeric(upper)),
                !upper.utf8.lexicographicallyPrecedes(lower.utf8)
            else {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Subtag", body: "\(first)..\(last)")
            }
            self.first = first
            self.last = last
        }

        public init(_ text: some StringProtocol) throws(IETF.RFC.`5646`.Registry.Error) {
            guard let dot = text.firstIndex(of: ".") else {
                try self.init(first: String(text), last: String(text))
                return
            }
            let second = text.index(after: dot)
            guard second < text.endIndex, text[second] == ".",
                !text[text.index(after: second)...].contains(".")
            else {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Subtag", body: String(text))
            }
            try self.init(first: String(text[..<dot]), last: String(text[text.index(after: second)...]))
        }
    }
}

extension IETF.RFC.`5646`.Registry.Subtags {

    public var isRange: Bool { first.lowercased() != last.lowercased() }

    public func contains(_ subtag: some StringProtocol) -> Bool {
        let text = subtag.lowercased()
        let lower = first.lowercased()
        let upper = last.lowercased()
        guard isRange else { return text == lower }
        guard text.utf8.count == lower.utf8.count,
            Self.isAlphabetic(lower) ? Self.isAlphabetic(text) : Self.isNumeric(text)
        else {
            return false
        }
        return !text.utf8.lexicographicallyPrecedes(lower.utf8) && !upper.utf8.lexicographicallyPrecedes(text.utf8)
    }

    static func isAlphabetic(_ text: String) -> Bool {
        text.utf8.allSatisfy { (0x61...0x7A).contains($0 | 0x20) }
    }

    static func isNumeric(_ text: String) -> Bool {
        text.utf8.allSatisfy { (0x30...0x39).contains($0) }
    }

    private static func isSubtag(_ text: String) -> Bool {
        (1...8).contains(text.utf8.count)
            && text.utf8.allSatisfy { (0x61...0x7A).contains($0 | 0x20) || (0x30...0x39).contains($0) }
    }
}

extension IETF.RFC.`5646`.Registry.Subtags: CustomStringConvertible {
    public var description: String { isRange ? "\(first)..\(last)" : first }
}
