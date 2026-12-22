import Standard_Library_Extensions

extension IETF.RFC.`5646` {

    @frozen public enum Error: Swift::Error, Equatable {

        case emptyTag

        case missingLanguageSubtag

        case invalidLanguageSubtag(String)

        case invalidScriptSubtag(String)

        case invalidRegionSubtag(String)

        case invalidVariantSubtag(String)

        case duplicateVariant(String)

        case invalidExtension(String)

        case duplicateExtensionSingleton(Character)

        case invalidPrivateUse(String)

        case invalidSubtagOrder(String)

        case invalidCharacters(String)

        case invalidSubtagLength(String, expected: String)
    }
}

extension IETF.RFC.`5646`.Error: Swift.Hashable {}
