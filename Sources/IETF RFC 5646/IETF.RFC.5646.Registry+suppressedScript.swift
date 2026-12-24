extension IETF.RFC.`5646`.Registry {

    public func hasSuppressedScript(_ tag: IETF.RFC.`5646`.Tag) -> Bool {
        guard let script = tag.script?.description else { return false }
        let record: Record? =
            if let extendedLanguage = tag.extendedLanguages.first {
                self.record(.extlang, subtag: extendedLanguage)
            } else {
                tag.language.flatMap { self.record(.language, subtag: $0.description) }
            }
        return record?.suppressScript?.value.lowercased() == script.lowercased()
    }

    public func removingSuppressedScript(_ tag: IETF.RFC.`5646`.Tag) -> IETF.RFC.`5646`.Tag {
        guard hasSuppressedScript(tag) else { return tag }
        return IETF.RFC.`5646`.Tag(
            language: tag.language,
            extendedLanguages: tag.extendedLanguages,
            script: nil,
            region: tag.region,
            variants: tag.variants,
            extensions: tag.extensions,
            privateUse: tag.privateUse
        )
    }
}
