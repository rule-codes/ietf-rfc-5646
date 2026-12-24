extension IETF.RFC.`5646`.Registry {

    public func invalidities(of tag: IETF.RFC.`5646`.Tag) -> [Invalidity] {
        guard tag.grandfathered == nil else { return [] }
        var subtags: [(Kind, String)] = []
        if let language = tag.language {
            subtags.append((.language, language.description))
        }
        subtags += tag.extendedLanguages.map { (Kind.extlang, $0) }
        if let script = tag.script {
            subtags.append((.script, script.description))
        }
        if let region = tag.region {
            subtags.append((.region, region.description))
        }
        subtags += tag.variants.map { (Kind.variant, $0) }

        var result: [Invalidity] = subtags.compactMap { kind, subtag in
            record(kind, subtag: subtag) == nil ? .unregistered(kind, subtag) : nil
        }
        result += tag.extendedLanguages.dropFirst().map(Invalidity.additionalExtendedLanguage)
        var variants: Set<String> = []
        for variant in tag.variants where !variants.insert(variant).inserted {
            result.append(.repeatedVariant(variant))
        }
        var singletons: Set<Character> = []
        for `extension` in tag.extensions where !singletons.insert(`extension`.singleton).inserted {
            result.append(.repeatedSingleton(`extension`.singleton))
        }
        return result
    }
}
