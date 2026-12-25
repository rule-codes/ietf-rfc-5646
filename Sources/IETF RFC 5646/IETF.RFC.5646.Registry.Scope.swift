extension IETF.RFC.`5646`.Registry {

    @frozen public enum Scope: String, Hashable, CaseIterable {
        case individual
        case macrolanguage
        case collection
        case special
        case privateUse = "private-use"
    }
}
