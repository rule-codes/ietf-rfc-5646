extension IETF.RFC.`5646`.Registry {

    @frozen public enum Kind: String, Hashable, Sendable, CaseIterable {
        case language
        case extlang
        case script
        case region
        case variant
        case grandfathered
        case redundant
    }
}
