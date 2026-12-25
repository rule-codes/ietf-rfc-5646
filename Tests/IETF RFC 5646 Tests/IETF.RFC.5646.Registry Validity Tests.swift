import IETF_RFC_5646
import Testing

private typealias Registry = IETF.RFC.`5646`.Registry
private typealias Tag = IETF.RFC.`5646`.Tag

private let text = """
    File-Date: 2009-09-01
    %%
    Type: language
    Subtag: en
    Description: English
    Added: 2009-09-01
    Suppress-Script: Latn
    %%
    Type: language
    Subtag: is
    Description: Icelandic
    Added: 2009-09-01
    Suppress-Script: Latn
    %%
    Type: language
    Subtag: sl
    Description: Slovenian
    Added: 2009-09-01
    %%
    Type: language
    Subtag: zh
    Description: Chinese
    Added: 2009-09-01
    Scope: macrolanguage
    %%
    Type: language
    Subtag: hak
    Description: Hakka
    Added: 2009-09-01
    %%
    Type: language
    Subtag: yue
    Description: Cantonese
    Added: 2009-09-01
    %%
    Type: language
    Subtag: tlh
    Description: Klingon
    Added: 2009-09-01
    %%
    Type: language
    Subtag: nn
    Description: Norwegian Nynorsk
    Added: 2009-09-01
    %%
    Type: extlang
    Subtag: hak
    Description: Hakka
    Added: 2009-09-01
    Preferred-Value: hak
    Prefix: zh
    %%
    Type: extlang
    Subtag: yue
    Description: Cantonese
    Added: 2009-09-01
    Preferred-Value: yue
    Prefix: zh
    %%
    Type: script
    Subtag: Latn
    Description: Latin
    Added: 2009-09-01
    %%
    Type: script
    Subtag: Hant
    Description: Han (Traditional variant)
    Added: 2009-09-01
    %%
    Type: region
    Subtag: US
    Description: United States
    Added: 2009-09-01
    %%
    Type: region
    Subtag: HK
    Description: Hong Kong
    Added: 2009-09-01
    %%
    Type: region
    Subtag: IT
    Description: Italy
    Added: 2009-09-01
    %%
    Type: region
    Subtag: CN
    Description: China
    Added: 2009-09-01
    %%
    Type: region
    Subtag: MM
    Description: Myanmar
    Added: 2009-09-01
    %%
    Type: region
    Subtag: BU
    Description: Burma
    Added: 2009-09-01
    Deprecated: 2009-09-01
    Preferred-Value: MM
    %%
    Type: region
    Subtag: QQ
    Description: A private use region, deprecated only for this test
    Added: 2009-09-01
    Deprecated: 2009-09-01
    %%
    Type: variant
    Subtag: rozaj
    Description: Resian
    Added: 2009-09-01
    Prefix: sl
    %%
    Type: variant
    Subtag: biske
    Description: The San Giorgio dialect of Resian
    Added: 2009-09-01
    Prefix: sl-rozaj
    %%
    Type: variant
    Subtag: 1994
    Description: Standardized Resian orthography
    Added: 2009-09-01
    Prefix: sl-rozaj
    Prefix: sl-rozaj-biske
    %%
    Type: variant
    Subtag: scotland
    Description: Scottish Standard English
    Added: 2009-09-01
    Prefix: en
    %%
    Type: variant
    Subtag: fonipa
    Description: International Phonetic Alphabet
    Added: 2009-09-01
    %%
    Type: grandfathered
    Tag: i-klingon
    Description: Klingon
    Added: 2009-09-01
    Deprecated: 2009-09-01
    Preferred-Value: tlh
    %%
    Type: grandfathered
    Tag: no-nyn
    Description: Norwegian Nynorsk
    Added: 2009-09-01
    Deprecated: 2009-09-01
    Preferred-Value: nn
    """

@Suite
struct `IETF.RFC.5646.Registry Validity Tests` {

    @Test(arguments: ["en", "zh-yue-Hant-HK", "sl-IT-rozaj-biske-1994", "x-whatever", "i-klingon", "i-default", "en-QQ"])
    func `a tag whose subtags are registered is valid`(value: String) throws {
        let registry = try Registry(text)
        #expect(registry.invalidities(of: try Tag(value)).isEmpty)
    }

    @Test
    func `a subtag the registry does not list makes a tag invalid`() throws {
        let registry = try Registry(text)
        #expect(
            registry.invalidities(of: try Tag("qqq-Xxxx-999"))
                == [.unregistered(.language, "qqq"), .unregistered(.script, "Xxxx"), .unregistered(.region, "999")]
        )
    }

    @Test
    func `no variant and no singleton appears twice`() throws {
        let registry = try Registry(text)
        #expect(
            registry.invalidities(of: try Tag("sl-rozaj-rozaj-a-bb-a-cc"))
                == [.repeatedVariant("rozaj"), .repeatedSingleton("a")]
        )
    }

    @Test
    func `a second extended language makes a tag invalid`() throws {
        let registry = try Registry(text)
        #expect(registry.invalidities(of: try Tag("zh-yue-hak")) == [.additionalExtendedLanguage("hak")])
    }

    @Test(arguments: [
        ("en-b-ccc-bbb-a-aaa-X-xyz", "en-a-aaa-b-ccc-bbb-x-xyz"),
        ("en-BU", "en-MM"),
        ("zh-hak", "hak"),
        ("i-klingon", "tlh"),
        ("no-nyn", "nn"),
        ("zh-yue-Hant-HK", "yue-Hant-HK"),
        ("en-QQ", "en-QQ"),
        ("sl-rozaj-biske", "sl-rozaj-biske"),
        ("i-default", "i-default"),
    ])
    func `the canonical form follows the three steps`(value: String, canonical: String) throws {
        let registry = try Registry(text)
        #expect(try registry.canonical(try Tag(value)).value == canonical)
    }

    @Test(arguments: [("hak-CN", "zh-hak-CN"), ("zh-hak-CN", "zh-hak-CN"), ("en-US", "en-US")])
    func `the extlang form puts the prefix before the language`(value: String, extended: String) throws {
        let registry = try Registry(text)
        #expect(try registry.extendedForm(try Tag(value)).value == extended)
    }

    @Test(arguments: [
        ("sl-IT-1994-biske-rozaj", "sl-IT-rozaj-biske-1994"),
        ("sl-IT-rozaj-biske-1994", "sl-IT-rozaj-biske-1994"),
        ("en-fonipa-scotland", "en-scotland-fonipa"),
    ])
    func `variants take the recommended order`(value: String, ordered: String) throws {
        let registry = try Registry(text)
        #expect(registry.reorderingVariants(try Tag(value)).value == ordered)
    }

    @Test(arguments: [("is-Latn", "is"), ("en-Latn-US", "en-US"), ("zh-Hant", "zh-Hant")])
    func `the suppressed script is found and removed`(value: String, without: String) throws {
        let registry = try Registry(text)
        let tag = try Tag(value)
        #expect(registry.hasSuppressedScript(tag) == (value != without))
        #expect(registry.removingSuppressedScript(tag).value == without)
    }
}
