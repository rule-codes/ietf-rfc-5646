import Cardinal
import IETF_RFC_5646
import ISO_15924
import ISO_3166_1
import ISO_639
import Testing

@Suite
struct `IETF.RFC.5646.Tag Tests` {
    @Test(arguments: ["x-whatever", "x-fr-CH", "x-a-b"])
    func `a tag of only private use has no primary language`(_ text: String) throws {
        let tag = try IETF.RFC.`5646`.Tag(text)
        #expect(tag.language == nil)
        #expect(tag.region == nil)
        #expect(tag.privateUse == text.lowercased().split(separator: "-").dropFirst().map(String.init))
    }

    @Test(arguments: [
        "en-GB-oed", "i-ami", "i-bnn", "i-default", "i-enochian", "i-hak", "i-klingon", "i-lux", "i-mingo",
        "i-navajo", "i-pwn", "i-tao", "i-tay", "i-tsu", "sgn-BE-FR", "sgn-BE-NL", "sgn-CH-DE",
    ])
    func `an irregular grandfathered tag is read in any case`(_ text: String) throws {
        for written in [text, text.uppercased(), text.lowercased()] {
            let tag = try IETF.RFC.`5646`.Tag(written)
            #expect(tag.value == text)
            #expect(tag.grandfathered?.isRegular == false)
            #expect(tag.language == nil)
        }
    }

    @Test(arguments: [
        "art-lojban", "cel-gaulish", "no-bok", "no-nyn", "zh-guoyu", "zh-hakka", "zh-min", "zh-min-nan", "zh-xiang",
    ])
    func `a regular grandfathered tag is known as grandfathered`(_ text: String) throws {
        let tag = try IETF.RFC.`5646`.Tag(text.uppercased())
        #expect(tag.value == text)
        #expect(tag.grandfathered?.isRegular == true)
        #expect(tag.language == nil)
        #expect(tag.variants.isEmpty)
    }

    @Test
    func `every registration is one of the grandfathered tags`() {
        #expect(IETF.RFC.`5646`.Tag.Grandfathered.allCases.count == 26)
        for registration in IETF.RFC.`5646`.Tag.Grandfathered.allCases {
            #expect(IETF.RFC.`5646`.Tag.Grandfathered(registration.rawValue) == registration)
        }
    }

    @Test
    func `an extended language subtag follows its primary language`() throws {
        let mandarin = try IETF.RFC.`5646`.Tag("zh-cmn-Hans-CN")
        #expect(mandarin.value == "zh-cmn-Hans-CN")
        #expect(mandarin.language?.description == "zh")
        #expect(mandarin.extendedLanguages == ["cmn"])
        #expect(mandarin.script == .iso15924(.Hans))
        #expect(mandarin.region == .alpha2(try ISO.`3166`.`1`.Alpha2("CN")))
        #expect(try IETF.RFC.`5646`.Tag("zh-YUE-hk").value == "zh-yue-HK")
    }

    @Test
    func `the grammar allows three extended language subtags and no more`() throws {
        #expect(try IETF.RFC.`5646`.Tag("zh-aaa-bbb-ccc").extendedLanguages == ["aaa", "bbb", "ccc"])
        #expect(throws: IETF.RFC.`5646`.Error.invalidSubtagOrder("zh-aaa-bbb-ccc-ddd")) {
            try IETF.RFC.`5646`.Tag("zh-aaa-bbb-ccc-ddd")
        }
    }

    @Test
    func `the steps of figure 8 truncate a tag`() throws {
        let tag = try IETF.RFC.`5646`.Tag("zh-Latn-CN-variant1-a-extend1-x-wadegile-private1")
        let steps = [
            "zh-Latn-CN-variant1-a-extend1-x-wadegile",
            "zh-Latn-CN-variant1-a-extend1",
            "zh-Latn-CN-variant1",
            "zh-Latn-CN",
            "zh-Latn",
            "zh",
        ]
        var shorter = tag
        for step in steps {
            shorter = try #require(shorter.truncated(to: Cardinal(UInt(shorter.value.dropLast().utf8.count))))
            #expect(shorter.value == step)
            #expect(tag.truncated(to: Cardinal(UInt(step.utf8.count)))?.value == step)
        }
        #expect(tag.truncated(to: Cardinal(UInt(tag.value.utf8.count))) == tag)
        #expect(tag.truncated(to: 1) == nil)
        #expect(try IETF.RFC.`5646`.Tag("i-klingon").truncated(to: 5) == nil)
    }

    @Test(arguments: ["en-Xxxx", "en-UK", "en-999", "en-830", "en-notreal", "qqq", "abcd", "en-840", "de-276"])
    func `a well-formed tag is read whatever the tables know`(_ text: String) throws {
        #expect(try IETF.RFC.`5646`.Tag(text).value == text)
    }

    @Test(arguments: [("en-x-AZE", "en-x-aze"), ("en-a-BBB", "en-a-bbb"), ("MN-cYRL-mn", "mn-Cyrl-MN")])
    func `case carries no meaning`(_ written: String, _ recommended: String) throws {
        let tag = try IETF.RFC.`5646`.Tag(written)
        #expect(tag.value == recommended)
        #expect(tag == (try IETF.RFC.`5646`.Tag(recommended)))
    }

    @Test(arguments: [" en ", "en\t", "en -US", "\nen"])
    func `white space is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5646`.Error.invalidCharacters(text)) {
            try IETF.RFC.`5646`.Tag(text)
        }
    }

    @Test(arguments: ["eng", "ger", "fre", "deu"])
    func `a well-formed tag is not rewritten into another`(_ text: String) throws {
        let tag = try IETF.RFC.`5646`.Tag(text)
        #expect(tag.value == text)
        #expect(tag.language == .other(try IETF.RFC.`5646`.Tag.Language.Code(text)))
    }

    @Test
    func `no part can hold a malformed subtag`() {
        #expect(throws: IETF.RFC.`5646`.Error.self) { try IETF.RFC.`5646`.Tag.Language.Code("e") }
        #expect(throws: IETF.RFC.`5646`.Error.self) { try IETF.RFC.`5646`.Tag.Language.Code("en-US") }
        #expect(throws: IETF.RFC.`5646`.Error.self) { try IETF.RFC.`5646`.Tag.Script.Code("Lat") }
        #expect(throws: IETF.RFC.`5646`.Error.self) { try IETF.RFC.`5646`.Tag.Region.Code("U1") }
        #expect(throws: IETF.RFC.`5646`.Error.self) { try IETF.RFC.`5646`.Tag.Region.Code("12") }
    }

    @Test(arguments: [("en-us", "US"), ("my-bu", "BU")])
    func `a region describes itself in uppercase`(_ text: String, _ region: String) throws {
        #expect(try IETF.RFC.`5646`.Tag(text).region?.description == region)
    }

    @Test(arguments: ["abcd", "abcde", "abcdefgh"])
    func `a primary language has up to eight letters`(_ text: String) throws {
        let tag = try IETF.RFC.`5646`.Tag(text + "-Latn")
        #expect(tag.language?.description == text)
        #expect(tag.extendedLanguages.isEmpty)
        #expect(tag.script == .iso15924(.Latn))
    }

    @Test(arguments: ["qaa", "qtz", "qaa-Qaaa", "sr-Qabx-RS"])
    func `the private use codes of ISO 639 and ISO 15924 are read`(_ text: String) throws {
        #expect(try IETF.RFC.`5646`.Tag(text).value == text)
    }

    @Test
    func `a script after a singleton belongs to the extension`() throws {
        let tag = try IETF.RFC.`5646`.Tag("fr-a-Latn")
        #expect(tag.script == nil)
        #expect(tag.extensions.map(\.values) == [["latn"]])
    }

    @Test(arguments: [
        "de", "fr", "ja", "i-enochian", "zh-Hant", "zh-Hans", "sr-Cyrl", "sr-Latn", "zh-cmn-Hans-CN", "cmn-Hans-CN",
        "zh-yue-HK", "yue-HK", "zh-Hans-CN", "sr-Latn-RS", "sl-rozaj", "sl-rozaj-biske", "sl-nedis", "de-CH-1901",
        "sl-IT-nedis", "hy-Latn-IT-arevela", "de-DE", "en-US", "es-419", "de-CH-x-phonebk", "az-Arab-x-AZE-derbend",
        "x-whatever", "qaa-Qaaa-QM-x-southern", "de-Qaaa", "sr-Latn-QM", "sr-Qaaa-RS", "en-US-u-islamcal",
        "zh-CN-a-myext-x-private", "en-a-myext-b-another",
    ])
    func `every example tag of appendix A is well-formed`(_ text: String) throws {
        let tag = try IETF.RFC.`5646`.Tag(text)
        #expect(tag.value.lowercased() == text.lowercased())
        #expect(tag.repeated.isEmpty)
    }

    @Test(arguments: ["de-419-DE", "a-DE"])
    func `the malformed examples of appendix A are refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5646`.Error.self) { try IETF.RFC.`5646`.Tag(text) }
    }

    @Test
    func `the example with a singleton twice is well-formed and not valid`() throws {
        #expect(try IETF.RFC.`5646`.Tag("ar-a-aaa-b-bbb-a-ccc").repeated == ["a"])
        #expect(try IETF.RFC.`5646`.Tag("en-rozaj-ROZAJ").repeated == ["rozaj"])
    }

    @Test
    func `a subtag code and a grandfathered tag are written in their registered case`() throws {
        #expect(IETF.RFC.`5646`.Tag.Grandfathered.iKlingon.description == "i-klingon")
        #expect(try IETF.RFC.`5646`.Tag.Language.Code("BH").description == "bh")
        #expect(try IETF.RFC.`5646`.Tag.Region.Code("qm").description == "QM")
        #expect(try IETF.RFC.`5646`.Tag.Script.Code("lATN").description == "Latn")
    }
}
