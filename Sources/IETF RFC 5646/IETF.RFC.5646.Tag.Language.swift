public import ISO_639

extension IETF.RFC.`5646`.Tag {

    @frozen public enum Language: Equatable, Hashable {

        case iso639(ISO.`639`.LanguageCode)

        case other(Code)
    }
}

extension IETF.RFC.`5646`.Tag.Language: CustomStringConvertible {
    public var description: String {
        switch self {
        case .iso639(let code):
            return code.description

        case .other(let code):
            return code.value
        }
    }
}

extension IETF.RFC.`5646`.Tag.Language {

    init(_ code: Code) {
        guard code.value.utf8.count <= 3 else {
            self = .other(code)
            return
        }
        do throws(ISO.`639`.Error) {
            let listed = try ISO.`639`.LanguageCode(code.value)
            self = listed.description == code.value ? .iso639(listed) : .other(code)
        } catch {
            self = .other(code)
        }
    }
}
