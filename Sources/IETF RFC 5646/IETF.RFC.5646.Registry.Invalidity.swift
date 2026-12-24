extension IETF.RFC.`5646`.Registry {

    @frozen public enum Invalidity: Hashable {
        case unregistered(Kind, String)
        case repeatedVariant(String)
        case repeatedSingleton(Character)
        case additionalExtendedLanguage(String)
    }
}
