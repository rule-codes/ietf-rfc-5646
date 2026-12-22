extension IETF.RFC.`5646`.Tag {

    @frozen public struct Extension: Equatable, Hashable {

        public let singleton: Character

        public let values: [String]
    }
}
