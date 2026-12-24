import Standard_Library_Extensions

extension IETF.RFC.`5646` {

    @frozen public enum Error: Swift::Error, Equatable {

        case emptyTag

        case invalidLanguageSubtag(String)

        case invalidScriptSubtag(String)

        case invalidRegionSubtag(String)

        case invalidExtension(String)

        case invalidPrivateUse(String)

        case invalidSubtagOrder(String)

        case invalidCharacters(String)
    }
}

extension IETF.RFC.`5646`.Error: Swift.Hashable {}
