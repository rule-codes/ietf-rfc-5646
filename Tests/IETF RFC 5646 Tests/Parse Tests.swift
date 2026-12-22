import Collection
import Testing

@testable import IETF_RFC_5646

@Suite
struct `Parse Tests` {

    @Suite
    struct Unit {}
}

extension `Parse Tests`.Unit {

    static func text(_ subtag: Collection.Slice.Bounded<UInt8>) -> String {
        var units: [UInt8] = []
        var position = subtag.startIndex
        while position < subtag.endIndex {
            units.append(subtag[position])
            position = subtag.index(after: position)
        }
        return String(decoding: units, as: UTF8.self)
    }

    @Test
    func `Tag.Parse splits a public byte slice into subtags`() {
        var input = Collection.Slice.Bounded<UInt8>(Array("en-Latn-US".utf8))
        let subtags = IETF.RFC.`5646`.Tag.Parse<Collection.Slice.Bounded<UInt8>>().parse(&input)
        #expect(subtags.map(`Parse Tests`.Unit.text) == ["en", "Latn", "US"])
    }

    @Test
    func `Tag.Parse keeps digits in a subtag and stops at the first byte that is neither`() {
        var input = Collection.Slice.Bounded<UInt8>(Array("sl-1994_x".utf8))
        let subtags = IETF.RFC.`5646`.Tag.Parse<Collection.Slice.Bounded<UInt8>>().parse(&input)
        #expect(subtags.map(`Parse Tests`.Unit.text) == ["sl", "1994"])
        #expect(`Parse Tests`.Unit.text(input) == "_x")
    }
}
