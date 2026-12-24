import IETF_RFC_3339
import IETF_RFC_5321
import IETF_RFC_5646
import Testing

@Suite
struct `IETF.RFC.5646.Extensions Tests` {

    private static let text = """
        %%
        Identifier: r
        Description: An example extension
        Added: 2004-06-28
        RFC: 0000
        Authority: Example authority
        Contact_Email: contact@example.org
        Mailing_List: list@example.org
        URL: https://example.org/a-registry-path-long-enough-to-be-folded-over-two-lines/registry
        %%
        """

    @Test
    func `a record reads its fields, Comments optional`() throws {
        let extensions = try IETF.RFC.`5646`.Extensions(Self.text)
        let record = try #require(extensions.record(identifier: "R"))
        #expect(record.description == "An example extension")
        #expect(record.comments == nil)
        #expect(record.added.description == "2004-06-28")
        #expect(record.contactEmail.address == "contact@example.org")
        #expect(extensions.record(identifier: "s") == nil)
    }

    @Test
    func `a written registry folds a long URL and reads back the same`() throws {
        let extensions = try IETF.RFC.`5646`.Extensions(Self.text)
        let written = extensions.description
        #expect(written.split(separator: "\r\n").allSatisfy { $0.utf8.count <= 72 })
        #expect(try IETF.RFC.`5646`.Extensions(written) == extensions)
    }

    @Test(arguments: ["Identifier: x", "Identifier: ab", "Identifier: -"])
    func `an identifier that is no extension singleton is refused`(identifier: String) {
        #expect(throws: IETF.RFC.`5646`.Registry.Error.self) {
            try IETF.RFC.`5646`.Extensions(Self.text.replacing("Identifier: r", with: identifier))
        }
    }

    @Test
    func `a record without one of its eight required fields is refused`() {
        #expect(throws: IETF.RFC.`5646`.Registry.Error.missingField("Authority")) {
            try IETF.RFC.`5646`.Extensions(Self.text.replacing("Authority:", with: "Other:"))
        }
    }
}
