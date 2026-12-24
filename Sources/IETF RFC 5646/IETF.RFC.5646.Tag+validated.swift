public import ISO_3166_1
public import ISO_639

extension IETF.RFC.`5646`.Tag {

    public init(
        language: Language,
        script: Script? = nil,
        region: Region? = nil
    ) {
        self.init(
            language: language,
            extendedLanguages: [],
            script: script,
            region: region,
            variants: [],
            extensions: [],
            privateUse: []
        )
    }

    public init(language alpha2: ISO.`639`.Alpha2, region: ISO.`3166`.`1`.Alpha2? = nil) {
        self.init(
            language: .iso639(ISO.`639`.LanguageCode(alpha2: alpha2, alpha3: ISO.`639`.Alpha3(alpha2))),
            region: region.map { .alpha2($0) }
        )
    }
}
