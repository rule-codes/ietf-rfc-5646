import ISO_3166_1
import ISO_639
import Testing

@testable import IETF_RFC_5646

enum `Language Tag Validated Tests` {}

extension `Language Tag Validated Tests` {
    @Suite
    struct `Language tag from validated subtags` {
        @Test
        func `a language alone equals the parsed tag`() throws {
            #expect(IETF.RFC.`5646`.Tag(language: ISO.`639`.Alpha2.ab) == (try IETF.RFC.`5646`.Tag("ab")))
        }

        @Test
        func `a language with a region equals the parsed tag`() throws {
            #expect(IETF.RFC.`5646`.Tag(language: ISO.`639`.Alpha2.en, region: ISO.`3166`.`1`.Alpha2.au) == (try IETF.RFC.`5646`.Tag("en-AU")))
        }

        @Test
        func `a language given by its subtag equals the parsed tag`() throws {
            #expect(IETF.RFC.`5646`.Tag(language: .other(try IETF.RFC.`5646`.Tag.Language.Code("bh"))) == (try IETF.RFC.`5646`.Tag("bh")))
        }
    }
}
