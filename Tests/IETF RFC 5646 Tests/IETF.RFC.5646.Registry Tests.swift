import IETF_RFC_3339
import IETF_RFC_5646
import Testing

@Suite
struct `IETF.RFC.5646.Registry Tests` {

    private static let text = """
        File-Date: 2004-06-28
        %%
        Type: language
        Subtag: zh
        Description: Chinese
        Added: 2004-06-28
        Scope: macrolanguage
        %%
        Type: language
        Subtag: is
        Description: Icelandic
        Added: 2004-06-28
        Suppress-Script: Latn
        %%
        Type: language
        Subtag: nb
        Description: Norwegian Bokmal
        Added: 2004-06-28
        Macrolanguage: no
        %%
        Type: language
        Subtag: qaa..qtz
        Description: Private use
        Added: 2004-06-28
        Scope: private-use
        %%
        Type: extlang
        Subtag: yue
        Description: Cantonese
        Added: 2004-06-28
        Preferred-Value: yue
        Prefix: zh
        %%
        Type: region
        Subtag: ZR
        Description: Zaire
        Added: 2004-06-28
        Deprecated: 2004-06-28
        Preferred-Value: CD
        %%
        Type: variant
        Subtag: biske
        Description: The San Giorgio dialect of Resian
        Description: The Bila dialect of Resian
        Added: 2004-06-28
        Prefix: sl-rozaj
        Comments: The dialect of San Giorgio/Bila is one of the
          four major local dialects of Resian
        %%
        Type: grandfathered
        Tag: i-klingon
        Description: Klingon
        Added: 2004-06-28
        Deprecated: 2004-06-28
        Preferred-Value: tlh
        """

    private static func registry() throws -> IETF.RFC.`5646`.Registry {
        try IETF.RFC.`5646`.Registry(text)
    }

    @Test
    func `the File-Date record is read first`() throws {
        let registry = try Self.registry()
        #expect(registry.fileDate.description == "2004-06-28")
        #expect(registry.records.count == 8)
    }

    @Test
    func `a written registry reads back the same`() throws {
        let registry = try Self.registry()
        let written = registry.description
        #expect(written.hasPrefix("File-Date: 2004-06-28\r\n%%\r\nType: language\r\nSubtag: zh\r\n"))
        #expect(try IETF.RFC.`5646`.Registry(written) == registry)
    }

    @Test(arguments: [
        "Type: language\nSubtag: zh\nDescription: Chinese\nAdded: 2004-06-28",
        "File-Date: 2004-06-28\n%%\nFile-Date: 2004-06-28",
        "File-Date: 2004-6-28",
        "",
    ])
    func `a File-Date record anywhere but first and once is refused`(text: String) {
        #expect(throws: IETF.RFC.`5646`.Registry.Error.self) {
            try IETF.RFC.`5646`.Registry(text)
        }
    }

    @Test(arguments: [
        ("a..c", "b", true), ("a..c", "d", false), ("11..13", "12", true), ("11..13", "14", false),
        ("qaa..qtz", "QDA", true), ("qaa..qtz", "qua", false), ("qaa..qtz", "qa", false),
    ])
    func `a range holds the subtags of its length in order`(range: String, subtag: String, held: Bool) throws {
        #expect(try IETF.RFC.`5646`.Registry.Subtags(range).contains(subtag) == held)
    }

    @Test(arguments: ["c..a", "a..13", "aa..zzz", "a...c", "a..b..c", ""])
    func `a body that is no subtag or range is refused`(text: String) {
        #expect(throws: IETF.RFC.`5646`.Registry.Error.self) {
            try IETF.RFC.`5646`.Registry.Subtags(text)
        }
    }

    @Test
    func `a record is found by type and subtag or by tag without regard to case`() throws {
        let registry = try Self.registry()
        #expect(registry.record(.language, subtag: "ZH")?.descriptions == ["Chinese"])
        #expect(registry.record(.language, subtag: "qab")?.descriptions == ["Private use"])
        #expect(registry.record(.region, subtag: "zr")?.preferredValue == "CD")
        #expect(registry.record(.extlang, subtag: "Yue")?.prefixes.map(\.value) == ["zh"])
        #expect(registry.record(tag: "I-Klingon")?.preferredValue == "tlh")
        #expect(registry.record(.script, subtag: "zh") == nil)
    }

    @Test
    func `a record holds the fields its type gives it`() throws {
        let registry = try Self.registry()
        #expect(registry.record(.language, subtag: "zh")?.scope == .macrolanguage)
        #expect(registry.record(.language, subtag: "is")?.scope == .individual)
        #expect(registry.record(.language, subtag: "is")?.suppressScript?.value == "Latn")
        #expect(registry.record(.language, subtag: "nb")?.macrolanguage?.value == "no")
        #expect(registry.record(.region, subtag: "ZR")?.scope == nil)
        #expect(registry.record(.variant, subtag: "biske")?.descriptions.count == 2)
        #expect(registry.record(.variant, subtag: "biske")?.comments.count == 1)
    }

    @Test
    func `the record of Appendix B for tarask reads`() throws {
        let fields = try IETF.RFC.`5646`.RecordJar(
            """
            Type: variant
            Subtag: tarask
            Description: Belarusian in Taraskievica orthography
            Prefix: be
            Comments: The subtag represents Branislau Taraskievic's Belarusian
              orthography as published in "Bielaruski klasycny pravapis" by
              Juras Buslakou, Vincuk Viacorka, Zmicier Sanko, and Zmicier Sauka
              (Vilnia-Miensk 2005).
            Added: 2004-06-28
            """
        ).records.first
        let record = try IETF.RFC.`5646`.Registry.Record(try #require(fields))
        #expect(record.prefixes.map(\.value) == ["be"])
        #expect(record.comments.first?.hasSuffix("Sauka (Vilnia-Miensk 2005).") == true)
    }

    @Test
    func `the letter case of a subtag follows its type`() throws {
        let registry = try IETF.RFC.`5646`.Registry(
            """
            File-Date: 2004-06-28
            %%
            Type: script
            Subtag: LATN
            Description: Latin
            Added: 2004-06-28
            %%
            Type: redundant
            Tag: ZH-hant
            Description: traditional Chinese
            Added: 2004-06-28
            """
        )
        #expect(registry.description.contains("Subtag: Latn\r\n"))
        #expect(registry.description.contains("Tag: zh-Hant\r\n"))
    }

    @Test
    func `a field that the RFC does not define is ignored`() throws {
        let registry = try IETF.RFC.`5646`.Registry(
            "File-Date: 2004-06-28\n%%\nType: language\nSubtag: de\nDescription: German\nAdded: 2004-06-28\nLater: x\nLater: y"
        )
        #expect(registry.records.first?.fields.map(\.name) == ["Type", "Subtag", "Description", "Added"])
    }

    @Test(arguments: [
        "Subtag: de\nDescription: German\nAdded: 2004-06-28",
        "Type: dialect\nSubtag: de\nDescription: German\nAdded: 2004-06-28",
        "Type: language\nDescription: German\nAdded: 2004-06-28",
        "Type: language\nTag: de\nDescription: German\nAdded: 2004-06-28",
        "Type: redundant\nSubtag: de\nDescription: German\nAdded: 2004-06-28",
        "Type: language\nSubtag: de\nAdded: 2004-06-28",
        "Type: language\nSubtag: de\nDescription: German",
        "Type: language\nSubtag: de\nSubtag: de\nDescription: German\nAdded: 2004-06-28",
        "Type: language\nSubtag: de\nDescription: German\nAdded: 2004-06-28\nPrefix: de",
        "Type: region\nSubtag: DE\nDescription: Germany\nAdded: 2004-06-28\nSuppress-Script: Latn",
        "Type: script\nSubtag: Latn\nDescription: Latin\nAdded: 2004-06-28\nScope: special",
        "Type: variant\nSubtag: rozaj\nDescription: Resian\nAdded: 2004-06-28\nMacrolanguage: sl",
        "Type: language\nSubtag: de\nDescription: German\nAdded: 2004-06-28\nScope: individual",
        "Type: language\nSubtag: iw\nDescription: Hebrew\nAdded: 2004-06-28\nPreferred-Value: he",
    ])
    func `a record its type does not allow is refused`(record: String) {
        #expect(throws: IETF.RFC.`5646`.Registry.Error.self) {
            try IETF.RFC.`5646`.Registry("File-Date: 2004-06-28\n%%\n" + record)
        }
    }

    @Test(arguments: [
        "Preferred-Value: yue",
        "Prefix: zh",
        "Preferred-Value: yue\nPrefix: zh\nPrefix: zh",
        "Preferred-Value: cmn\nPrefix: zh",
        "Preferred-Value: yue\nPrefix: zh-gan",
    ])
    func `an extlang record that breaks section 2.2.2 is refused`(fields: String) {
        let record = "Type: extlang\nSubtag: yue\nDescription: Cantonese\nAdded: 2004-06-28\n"
        #expect(throws: IETF.RFC.`5646`.Registry.Error.self) {
            try IETF.RFC.`5646`.Registry("File-Date: 2004-06-28\n%%\n" + record + fields)
        }
    }
}
