public import ISO_15924

extension IETF.RFC.`5646`.Tag {

    @frozen public enum Script: Equatable, Hashable {

        case iso15924(ISO.`15924`.Alpha4)

        case other(Code)
    }
}

extension IETF.RFC.`5646`.Tag.Script: CustomStringConvertible {
    public var description: String {
        switch self {
        case .iso15924(let code):
            return code.value

        case .other(let code):
            return code.value
        }
    }
}

extension IETF.RFC.`5646`.Tag.Script {

    init(_ code: Code) {
        do throws(ISO.`15924`.Alpha4.Error) {
            self = .iso15924(try ISO.`15924`.Alpha4(code.value))
        } catch {
            self = .other(code)
        }
    }
}
