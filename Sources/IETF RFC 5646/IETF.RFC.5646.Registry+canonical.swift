extension IETF.RFC.`5646`.Registry {

    public func canonical(_ tag: IETF.RFC.`5646`.Tag) throws(IETF.RFC.`5646`.Error) -> IETF.RFC.`5646`.Tag {
        let sorted = Self.sortingExtensions(tag)
        if let preferred = record(tag: sorted.value)?.preferredValue {
            return try replacingSubtags(IETF.RFC.`5646`.Tag(preferred))
        }
        return try replacingSubtags(sorted)
    }

    public func extendedForm(_ tag: IETF.RFC.`5646`.Tag) throws(IETF.RFC.`5646`.Error) -> IETF.RFC.`5646`.Tag {
        let canonical = try canonical(tag)
        guard canonical.extendedLanguages.isEmpty, let language = canonical.language,
            let prefix = record(.extlang, subtag: language.description)?.prefixes.first
        else {
            return canonical
        }
        return try IETF.RFC.`5646`.Tag("\(prefix.value)-\(canonical.value)")
    }

    private static func sortingExtensions(_ tag: IETF.RFC.`5646`.Tag) -> IETF.RFC.`5646`.Tag {
        guard tag.grandfathered == nil else { return tag }
        return IETF.RFC.`5646`.Tag(
            language: tag.language,
            extendedLanguages: tag.extendedLanguages,
            script: tag.script,
            region: tag.region,
            variants: tag.variants,
            extensions: tag.extensions.sorted { $0.singleton < $1.singleton },
            privateUse: tag.privateUse
        )
    }

    private func replacingSubtags(
        _ tag: IETF.RFC.`5646`.Tag
    ) throws(IETF.RFC.`5646`.Error) -> IETF.RFC.`5646`.Tag {
        guard tag.grandfathered == nil else { return tag }
        var language = tag.language?.description
        var extendedLanguages = tag.extendedLanguages

        if let first = extendedLanguages.first,
            let preferred = record(.extlang, subtag: first)?.preferredValue
        {
            let replacement = try IETF.RFC.`5646`.Tag(preferred)
            language = replacement.language?.description
            extendedLanguages.replaceSubrange(0..<1, with: replacement.extendedLanguages)
        }

        var subtags: [String] = []
        subtags.reserveCapacity(tag.value.utf8.count / 2 + 1)
        if let language {
            subtags.append(replacement(.language, language))
        }
        subtags += extendedLanguages
        if let script = tag.script {
            subtags.append(replacement(.script, script.description))
        }
        if let region = tag.region {
            subtags.append(replacement(.region, region.description))
        }
        subtags += tag.variants.map { replacement(.variant, $0) }
        for `extension` in tag.extensions {
            subtags.append(String(`extension`.singleton))
            subtags += `extension`.values
        }
        if !tag.privateUse.isEmpty {
            subtags.append("x")
            subtags += tag.privateUse
        }
        return try IETF.RFC.`5646`.Tag(subtags.joined(separator: "-"))
    }

    private func replacement(_ kind: Kind, _ subtag: String) -> String {
        record(kind, subtag: subtag)?.preferredValue ?? subtag
    }
}
