extension IETF.RFC.`5646`.Registry {

    public func reorderingVariants(_ tag: IETF.RFC.`5646`.Tag) -> IETF.RFC.`5646`.Tag {
        guard tag.variants.count > 1 else { return tag }
        let present = Set(tag.variants)
        var preceding: [String: Set<String>] = [:]
        var general: Set<String> = []
        for variant in present {
            let prefixes = record(.variant, subtag: variant)?.prefixes ?? []
            if prefixes.isEmpty { general.insert(variant) }
            preceding[variant] = Set(prefixes.flatMap(\.variants)).intersection(present).subtracting([variant])
        }

        var remaining = tag.variants.sorted {
            (general.contains($0) ? 1 : 0, $0) < (general.contains($1) ? 1 : 0, $1)
        }
        var ordered: [String] = []
        var placed: Set<String> = []
        ordered.reserveCapacity(remaining.count)
        while !remaining.isEmpty {
            var next: Int?
            for index in remaining.indices {
                let before = preceding[remaining[index], default: []]
                guard before.isSubset(of: placed) else { continue }
                if let last = ordered.last, before.contains(last) {
                    next = index
                    break
                }
                next = next ?? index
            }
            let variant = remaining.remove(at: next ?? remaining.startIndex)
            placed.insert(variant)
            ordered.append(variant)
        }

        return IETF.RFC.`5646`.Tag(
            language: tag.language,
            extendedLanguages: tag.extendedLanguages,
            script: tag.script,
            region: tag.region,
            variants: ordered,
            extensions: tag.extensions,
            privateUse: tag.privateUse
        )
    }
}
