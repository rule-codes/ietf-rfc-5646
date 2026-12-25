extension IETF.RFC.`5646`.RecordJar {

    @frozen public enum Error: Swift::Error, Hashable {

        case invalidLine(Int)

        case invalidName(String)

        case invalidBody(String)
    }
}
