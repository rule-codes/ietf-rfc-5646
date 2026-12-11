extension IETF.RFC.`5646`.Tag {

    @frozen public struct Extension: Sendable, Equatable, Hashable {

        public let singleton: Character

        public let values: [String]
    }
}
