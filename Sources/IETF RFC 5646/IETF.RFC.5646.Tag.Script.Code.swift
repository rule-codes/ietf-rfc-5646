import ASCII
import Standard_Library_Extensions

extension IETF.RFC.`5646`.Tag.Script {

    @frozen public struct Code: Equatable, Hashable {

        public let value: String

        public init(_ value: some StringProtocol) throws(IETF.RFC.`5646`.Error) {
            let text = String(value)
            guard text.utf8.count == 4, text.allSatisfy({ $0.ascii.isLetter }) else {
                throw IETF.RFC.`5646`.Error.invalidScriptSubtag(text)
            }
            self.value = text.prefix(1).uppercased() + text.dropFirst().lowercased()
        }
    }
}

extension IETF.RFC.`5646`.Tag.Script.Code: CustomStringConvertible {
    public var description: String { value }
}
