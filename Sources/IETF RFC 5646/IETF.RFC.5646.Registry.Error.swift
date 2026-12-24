extension IETF.RFC.`5646`.Registry {

    @frozen public enum Error: Swift::Error, Hashable, Sendable {

        case format(IETF.RFC.`5646`.RecordJar.Error)

        case missingFileDate

        case missingField(String)

        case repeatedField(String)

        case disallowedField(String, IETF.RFC.`5646`.Registry.Kind)

        case preferredValueWithoutDeprecated

        case invalidValue(field: String, body: String)
    }
}
