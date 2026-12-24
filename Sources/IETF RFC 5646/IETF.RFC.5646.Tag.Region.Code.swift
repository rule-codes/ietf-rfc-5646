import ASCII
import Standard_Library_Extensions

extension IETF.RFC.`5646`.Tag.Region {

    @frozen public struct Code: Equatable, Hashable {

        public let value: String

        public init(_ value: some StringProtocol) throws(IETF.RFC.`5646`.Error) {
            let text = String(value)
            let isAlpha2 = text.utf8.count == 2 && text.allSatisfy { $0.ascii.isLetter }
            let isNumeric = text.utf8.count == 3 && text.allSatisfy { $0.ascii.isDigit }
            guard isAlpha2 || isNumeric else {
                throw IETF.RFC.`5646`.Error.invalidRegionSubtag(text)
            }
            self.value = text.uppercased()
        }
    }
}

extension IETF.RFC.`5646`.Tag.Region.Code {

    public var isReserved: Bool {
        guard value.utf8.count == 2 else { return false }
        if Self.reserved.contains(value) {
            return true
        }
        return value.first == "X" || (value.first == "Q" && value.last.map { $0 >= "M" } == true)
    }

    static let reserved: Set<String> = [
        "AC", "CP", "CQ", "DG", "EA", "EU", "EZ", "IC", "TA", "UN",
        "AN", "BU", "CS", "DD", "FX", "NT", "SU", "TP", "YD", "YU", "ZR",
        "AA", "ZZ",
    ]
}

extension IETF.RFC.`5646`.Tag.Region.Code: CustomStringConvertible {
    public var description: String { value }
}
