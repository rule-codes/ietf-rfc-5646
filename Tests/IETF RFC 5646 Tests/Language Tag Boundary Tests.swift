import Testing

@testable import IETF_RFC_5646

enum `Language Tag Boundary Tests` {}

extension `Language Tag Boundary Tests` {
    @Suite
    struct `Language tag grammar boundaries` {
        @Test(arguments: [
            "en-", "-en", "en--US", "en-a", "en-x", "en-x-", "en-abcdefghi", "en-US-abc", "en-rozaj-ROZAJ", "en-a-bbb-a-ccc", "en-x-abcdefghi", "en-x-a!b", "en-a-abcdefghi", "en-a-b!c",
        ])
        func `malformed tags are rejected`(_ tag: String) {
            #expect(throws: IETF.RFC.`5646`.Error.self) { try IETF.RFC.`5646`.Tag(tag) }
        }

        @Test(arguments: ["en-1996", "de-CH-1901", "sl-rozaj-biske", "en-a-bbb-x-a-ccc", "en-a-bb-12345678", "en-Latn-US-valencia", "en-x-a-12345678"])
        func `well-formed edge tags are accepted`(_ tag: String) throws {
            _ = try IETF.RFC.`5646`.Tag(tag)
        }
    }
}

extension `Language Tag Boundary Tests`.`Language tag grammar boundaries` {
    @Test
    func `a three letter language and a digit extension singleton are read`() throws {
        let tag = try IETF.RFC.`5646`.Tag("ast-0-abc")
        #expect(tag.language.description == "ast")
        #expect(tag.extensions.map(\.singleton) == ["0"])
    }

    @Test
    func `a numeric area region describes itself by its code`() throws {
        #expect(try IETF.RFC.`5646`.Tag.Region.Area("419").description == "419")
    }
}
