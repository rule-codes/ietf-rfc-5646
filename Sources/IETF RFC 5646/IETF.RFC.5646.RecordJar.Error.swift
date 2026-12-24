extension IETF.RFC.`5646`.RecordJar {

    @frozen public enum Error: Swift::Error, Hashable, Sendable {

        case invalidLine(Int)

        case invalidName(String)

        case invalidBody(String)
    }
}
