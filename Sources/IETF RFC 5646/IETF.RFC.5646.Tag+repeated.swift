extension IETF.RFC.`5646`.Tag {

    public var repeated: [String] {
        Self.repeated(in: variants) + Self.repeated(in: extensions.map { String($0.singleton) })
    }

    private static func repeated(in subtags: [String]) -> [String] {
        var seen: Set<String> = []
        var result: [String] = []
        for subtag in subtags where !seen.insert(subtag).inserted && !result.contains(subtag) {
            result.append(subtag)
        }
        return result
    }
}
