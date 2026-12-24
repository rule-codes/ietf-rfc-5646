public import ISO_3166_1

extension IETF.RFC.`5646`.Tag {

    @frozen public enum Region: Equatable, Hashable {

        case alpha2(ISO.`3166`.`1`.Alpha2)

        case numeric(ISO.`3166`.`1`.Numeric)

        case area(Area)

        case other(Code)
    }
}

extension IETF.RFC.`5646`.Tag.Region: CustomStringConvertible {
    public var description: String {
        switch self {
        case .alpha2(let code):
            return code.value.uppercased()

        case .numeric(let code):
            return code.value

        case .area(let code):
            return code.value

        case .other(let code):
            return code.value
        }
    }
}

extension IETF.RFC.`5646`.Tag.Region {

    init(_ code: Code) {
        if code.value.utf8.count == 2 {
            do throws(ISO.`3166`.`1`.Alpha2.Error) {
                self = .alpha2(try ISO.`3166`.`1`.Alpha2(code.value))
            } catch {
                self = .other(code)
            }
            return
        }
        do throws(ISO.`3166`.`1`.Numeric.Error) {
            self = .numeric(try ISO.`3166`.`1`.Numeric(code.value))
        } catch {
            do throws(IETF.RFC.`5646`.Error) {
                self = .area(try Area(code.value))
            } catch {
                self = .other(code)
            }
        }
    }
}
