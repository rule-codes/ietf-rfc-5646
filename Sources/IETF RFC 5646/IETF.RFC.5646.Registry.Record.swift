public import IETF_RFC_3339

extension IETF.RFC.`5646`.Registry {

    public struct Record: Hashable, Sendable {

        public let kind: IETF.RFC.`5646`.Registry.Kind

        public let key: Key

        public let descriptions: [String]

        public let added: IETF.RFC.`3339`.FullDate

        public let deprecated: IETF.RFC.`3339`.FullDate?

        public let preferredValue: String?

        public let prefixes: [IETF.RFC.`5646`.Tag]

        public let suppressScript: IETF.RFC.`5646`.Tag.Script.Code?

        public let macrolanguage: IETF.RFC.`5646`.Tag.Language.Code?

        public let scope: IETF.RFC.`5646`.Registry.Scope?

        public let comments: [String]

        public init(
            kind: IETF.RFC.`5646`.Registry.Kind,
            key: Key,
            descriptions: [String],
            added: IETF.RFC.`3339`.FullDate,
            deprecated: IETF.RFC.`3339`.FullDate? = nil,
            preferredValue: String? = nil,
            prefixes: [IETF.RFC.`5646`.Tag] = [],
            suppressScript: IETF.RFC.`5646`.Tag.Script.Code? = nil,
            macrolanguage: IETF.RFC.`5646`.Tag.Language.Code? = nil,
            scope: IETF.RFC.`5646`.Registry.Scope? = nil,
            comments: [String] = []
        ) throws(IETF.RFC.`5646`.Registry.Error) {
            let isLanguage = kind == .language || kind == .extlang
            let key = try key.cased(for: kind)
            guard !descriptions.isEmpty else {
                throw IETF.RFC.`5646`.Registry.Error.missingField("Description")
            }
            for (field, bodies) in [("Description", descriptions), ("Comments", comments)] {
                for body in bodies where !Self.isText(body) {
                    throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: field, body: body)
                }
            }
            if let preferredValue, !Self.isLanguageRange(preferredValue) {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Preferred-Value", body: preferredValue)
            }
            if !prefixes.isEmpty, kind != .extlang, kind != .variant {
                throw IETF.RFC.`5646`.Registry.Error.disallowedField("Prefix", kind)
            }
            if !isLanguage {
                if suppressScript != nil {
                    throw IETF.RFC.`5646`.Registry.Error.disallowedField("Suppress-Script", kind)
                }
                if macrolanguage != nil {
                    throw IETF.RFC.`5646`.Registry.Error.disallowedField("Macrolanguage", kind)
                }
                if scope != nil {
                    throw IETF.RFC.`5646`.Registry.Error.disallowedField("Scope", kind)
                }
            }
            if kind == .extlang {
                try Self.checkExtendedLanguage(
                    key: key,
                    deprecated: deprecated,
                    preferredValue: preferredValue,
                    prefixes: prefixes
                )
            } else if preferredValue != nil, deprecated == nil {
                throw IETF.RFC.`5646`.Registry.Error.preferredValueWithoutDeprecated
            }

            self.kind = kind
            self.key = key
            self.descriptions = descriptions
            self.added = added
            self.deprecated = deprecated
            self.preferredValue = preferredValue
            self.prefixes = prefixes
            self.suppressScript = suppressScript
            self.macrolanguage = macrolanguage
            self.scope = isLanguage ? scope ?? .individual : nil
            self.comments = comments
        }
    }
}

extension IETF.RFC.`5646`.Registry.Record {

    private static func checkExtendedLanguage(
        key: Key,
        deprecated: IETF.RFC.`3339`.FullDate?,
        preferredValue: String?,
        prefixes: [IETF.RFC.`5646`.Tag]
    ) throws(IETF.RFC.`5646`.Registry.Error) {
        guard let prefix = prefixes.first else {
            throw IETF.RFC.`5646`.Registry.Error.missingField("Prefix")
        }
        guard prefixes.count == 1 else {
            throw IETF.RFC.`5646`.Registry.Error.repeatedField("Prefix")
        }
        guard prefix.extendedLanguages.isEmpty else {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Prefix", body: prefix.value)
        }
        guard let preferredValue else {
            throw IETF.RFC.`5646`.Registry.Error.missingField("Preferred-Value")
        }
        guard case .subtag(let subtags) = key, deprecated != nil || subtags.contains(preferredValue) else {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Preferred-Value", body: preferredValue)
        }
    }

    private static func isText(_ body: String) -> Bool {
        body.utf8.first != 0x20 && body.utf8.last != 0x20 && !body.isEmpty
            && body.utf8.allSatisfy { $0 >= 0x20 }
    }

    private static func isLanguageRange(_ value: String) -> Bool {
        value.split(separator: "-", omittingEmptySubsequences: false).allSatisfy { subtag in
            (1...8).contains(subtag.utf8.count)
                && subtag.utf8.allSatisfy { (0x61...0x7A).contains($0 | 0x20) || (0x30...0x39).contains($0) }
        }
    }
}
