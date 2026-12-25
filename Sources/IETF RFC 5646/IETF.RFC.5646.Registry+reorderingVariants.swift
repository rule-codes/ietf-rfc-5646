extension IETF.RFC.`5646`.Registry {

    public func reorderingVariants(_ tag: IETF.RFC.`5646`.Tag) -> IETF.RFC.`5646`.Tag {
        guard tag.variants.count > 1 else { return tag }
        var remaining = tag.variants.map { variant in
            let prefixes = record(.variant, subtag: variant)?.prefixes ?? []
            let before = prefixes.flatMap({ $0.variants }).filter { $0 != variant && tag.variants.contains($0) }
            return (variant: variant, isGeneral: prefixes.isEmpty, before: before)
        }
        remaining.sort { ($0.isGeneral ? 1 : 0, $0.variant) < ($1.isGeneral ? 1 : 0, $1.variant) }
        var ordered: [String] = []
        ordered.reserveCapacity(remaining.count)
        while !remaining.isEmpty {
            var next: Int?
            for index in remaining.indices {
                let before = remaining[index].before
                guard before.allSatisfy(ordered.contains) else { continue }
                if let last = ordered.last, before.contains(last) {
                    next = index
                    break
                }
                next = next ?? index
            }
            ordered.append(remaining.remove(at: next ?? remaining.startIndex).variant)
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
