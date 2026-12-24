import ASCII
import Standard_Library_Extensions

extension IETF.RFC.`5646` {

    @frozen public struct Tag {

        public let value: String

        public let language: Language?

        public let extendedLanguages: [String]

        public let script: Script?

        public let region: Region?

        public let variants: [String]

        public let extensions: [Extension]

        public let privateUse: [String]

        public let grandfathered: Grandfathered?

        public init(_ value: some StringProtocol) throws(IETF.RFC.`5646`.Error) {
            let text = String(value)
            guard !text.isEmpty else {
                throw IETF.RFC.`5646`.Error.emptyTag
            }
            guard text.allSatisfy({ $0.ascii.isLetter || $0.ascii.isDigit || $0 == "-" }) else {
                throw IETF.RFC.`5646`.Error.invalidCharacters(text)
            }

            if let grandfathered = Grandfathered(text) {
                self.init(grandfathered: grandfathered)
                return
            }

            let subtags: [String] = {
                let bytes = text.utf8
                var result: [String] = []
                result.reserveCapacity(bytes.reduce(1) { count, byte in byte == 0x2D ? count + 1 : count })
                var start = bytes.startIndex
                for idx in bytes.indices where bytes[idx] == 0x2D {
                    result.append(String(decoding: bytes[start..<idx], as: UTF8.self))
                    start = bytes.index(after: idx)
                }
                result.append(String(decoding: bytes[start..<bytes.endIndex], as: UTF8.self))
                return result
            }()

            var index = 0

            var language: Language?
            var extendedLanguages: [String] = []
            var script: Script?
            var region: Region?
            var variants: [String] = []
            var extensions: [Extension] = []

            if !Self.isPrivateUseSingleton(subtags[0]) {
                let code = try Language.Code(subtags[0])
                language = Language(code)
                index += 1

                if code.value.utf8.count <= 3 {
                    while index < subtags.count, extendedLanguages.count < 3, Self.isExtendedLanguage(subtags[index]) {
                        extendedLanguages.append(subtags[index].lowercased())
                        index += 1
                    }
                }

                if index < subtags.count, Self.isScript(subtags[index]) {
                    script = Script(try Script.Code(subtags[index]))
                    index += 1
                }

                if index < subtags.count, Self.isRegion(subtags[index]) {
                    region = Region(try Region.Code(subtags[index]))
                    index += 1
                }

                while index < subtags.count, Self.isVariant(subtags[index]) {
                    variants.append(subtags[index].lowercased())
                    index += 1
                }

                while index < subtags.count, Self.isExtensionSingleton(subtags[index]) {
                    guard let singleton = subtags[index].lowercased().first else {
                        throw IETF.RFC.`5646`.Error.invalidExtension(text)
                    }
                    index += 1

                    var values: [String] = []
                    while index < subtags.count, (2...8).contains(subtags[index].utf8.count) {
                        values.append(subtags[index].lowercased())
                        index += 1
                    }
                    guard !values.isEmpty else {
                        throw IETF.RFC.`5646`.Error.invalidExtension(String(singleton))
                    }

                    extensions.append(Extension(singleton: singleton, values: values))
                }
            }

            var privateUse: [String] = []
            if index < subtags.count, Self.isPrivateUseSingleton(subtags[index]) {
                index += 1
                while index < subtags.count {
                    privateUse.append(subtags[index].lowercased())
                    index += 1
                }
                guard !privateUse.isEmpty, privateUse.allSatisfy({ (1...8).contains($0.utf8.count) }) else {
                    throw IETF.RFC.`5646`.Error.invalidPrivateUse(text)
                }
            }

            guard index == subtags.count else {
                throw IETF.RFC.`5646`.Error.invalidSubtagOrder(text)
            }

            self.init(
                language: language,
                extendedLanguages: extendedLanguages,
                script: script,
                region: region,
                variants: variants,
                extensions: extensions,
                privateUse: privateUse
            )
        }
    }
}

extension IETF.RFC.`5646`.Tag {

    init(
        language: Language?,
        extendedLanguages: [String],
        script: Script?,
        region: Region?,
        variants: [String],
        extensions: [Extension],
        privateUse: [String]
    ) {
        var value = language?.description ?? ""
        for subtag in extendedLanguages {
            value += "-\(subtag)"
        }
        if let script {
            value += "-\(script.description)"
        }
        if let region {
            value += "-\(region.description)"
        }
        for variant in variants {
            value += "-\(variant)"
        }
        for `extension` in extensions {
            value += "-\(`extension`.singleton)"
            for subtag in `extension`.values {
                value += "-\(subtag)"
            }
        }
        if !privateUse.isEmpty {
            value += value.isEmpty ? "x" : "-x"
            for subtag in privateUse {
                value += "-\(subtag)"
            }
        }

        self.value = value
        self.language = language
        self.extendedLanguages = extendedLanguages
        self.script = script
        self.region = region
        self.variants = variants
        self.extensions = extensions
        self.privateUse = privateUse
        self.grandfathered = nil
    }

    public init(grandfathered: Grandfathered) {
        self.value = grandfathered.rawValue
        self.language = nil
        self.extendedLanguages = []
        self.script = nil
        self.region = nil
        self.variants = []
        self.extensions = []
        self.privateUse = []
        self.grandfathered = grandfathered
    }
}

extension IETF.RFC.`5646`.Tag {

    private static func isExtendedLanguage(_ subtag: String) -> Bool {
        subtag.utf8.count == 3 && subtag.allSatisfy { $0.ascii.isLetter }
    }

    private static func isScript(_ subtag: String) -> Bool {
        subtag.utf8.count == 4 && subtag.allSatisfy { $0.ascii.isLetter }
    }

    private static func isRegion(_ subtag: String) -> Bool {
        (subtag.utf8.count == 2 && subtag.allSatisfy { $0.ascii.isLetter })
            || (subtag.utf8.count == 3 && subtag.allSatisfy { $0.ascii.isDigit })
    }

    private static func isVariant(_ subtag: String) -> Bool {
        let minimum = subtag.first?.ascii.isDigit == true ? 4 : 5
        return (minimum...8).contains(subtag.utf8.count)
    }

    private static func isExtensionSingleton(_ subtag: String) -> Bool {
        subtag.utf8.count == 1 && !isPrivateUseSingleton(subtag)
    }

    private static func isPrivateUseSingleton(_ subtag: String) -> Bool {
        subtag == "x" || subtag == "X"
    }
}

extension IETF.RFC.`5646`.Tag: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.value == rhs.value
    }
}

extension IETF.RFC.`5646`.Tag: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(value)
    }
}

extension IETF.RFC.`5646`.Tag: CustomStringConvertible {
    public var description: String { value }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`5646`.Tag: Codable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(value)
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            try self.init(string)
        }
    }
#endif
