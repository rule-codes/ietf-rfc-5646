import IETF_RFC_5646
import Testing

@Suite
struct `IETF.RFC.5646.RecordJar Tests` {

    @Test
    func `the File-Date record of Figure 4 reads and writes`() throws {
        let jar = try IETF.RFC.`5646`.RecordJar("File-Date: 2004-06-28\r\n%%\r\n")
        #expect(jar.records.map { $0.map(\.name) } == [["File-Date"]])
        #expect(jar.records.first?.first?.body == "2004-06-28")
        #expect(jar.description == "File-Date: 2004-06-28\r\n")
    }

    @Test
    func `the empty form of Figure 6 reads as one record of nine fields`() throws {
        let form = """
            %%
            Identifier:
            Description:
            Comments:
            Added:
            RFC:
            Authority:
            Contact_Email:
            Mailing_List:
            URL:
            %%
            """
        let jar = try IETF.RFC.`5646`.RecordJar(form)
        #expect(jar.records.count == 1)
        #expect(
            jar.records.first?.map(\.name) == [
                "Identifier", "Description", "Comments", "Added", "RFC", "Authority", "Contact_Email",
                "Mailing_List", "URL",
            ]
        )
        #expect(jar.records.first?.allSatisfy { $0.body.isEmpty } == true)
    }

    @Test
    func `a folded body is one logical line`() throws {
        let jar = try IETF.RFC.`5646`.RecordJar(
            "Comments: The dialect of San Giorgio/Bila is one of the\r\n  four major local dialects of Resian\r\n"
        )
        #expect(
            jar.records.first?.first?.body
                == "The dialect of San Giorgio/Bila is one of the four major local dialects of Resian"
        )
    }

    @Test
    func `a long body is written in lines of at most 72 bytes and reads back`() throws {
        let body =
            "The subtag represents Branislau Taraskievic's Belarusian orthography as published in "
            + "\"Bielaruski klasycny pravapis\" by Juras Buslakou, Vincuk Viacorka, Zmicier Sanko, and Zmicier Sauka"
        let field = try IETF.RFC.`5646`.RecordJar.Field(name: "Comments", body: body)
        let written = IETF.RFC.`5646`.RecordJar(records: [[field]]).description
        let lines = written.split(separator: "\r\n")
        #expect(lines.count > 2)
        #expect(lines.allSatisfy { $0.utf8.count <= 72 })
        #expect(try IETF.RFC.`5646`.RecordJar(written).records == [[field]])
    }

    @Test(arguments: ["ж", "é", "e\u{301}", "語"])
    func `a word too long for one line is never parted inside a character`(character: String) throws {
        let body = String(repeating: character, count: 100)
        let field = try IETF.RFC.`5646`.RecordJar.Field(name: "Description", body: body)
        let lines = field.description.split(separator: "\r\n")
        #expect(lines.count > 1)
        #expect(lines.allSatisfy { $0.utf8.count <= 72 })
        let joined = lines.joined().dropFirst("Description: ".count).filter { $0 != " " }
        #expect(Array(joined.utf8) == Array(body.utf8))
    }

    @Test(arguments: ["no separator", "  a continuation first", "Bad name: x", "-name: x", "A: x\r\n\r\nB: y"])
    func `a line outside the grammar of Figure 3 is refused`(text: String) {
        #expect(throws: IETF.RFC.`5646`.RecordJar.Error.self) {
            try IETF.RFC.`5646`.RecordJar(text)
        }
    }
}
