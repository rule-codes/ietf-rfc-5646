import ASCII
import Standard_Library_Extensions

extension IETF.RFC.`5646`.Tag.Language {

    @frozen public struct Code: Equatable, Hashable {

        public let value: String

        public init(_ value: some StringProtocol) throws(IETF.RFC.`5646`.Error) {
            let text = String(value)
            guard (2...8).contains(text.utf8.count) else {
                throw IETF.RFC.`5646`.Error.invalidLanguageSubtag(text)
            }
            guard text.allSatisfy({ $0.ascii.isLetter }) else {
                throw IETF.RFC.`5646`.Error.invalidCharacters(text)
            }
            self.value = text.lowercased()
        }
    }
}

extension IETF.RFC.`5646`.Tag.Language.Code: CustomStringConvertible {
    public var description: String { value }
}
