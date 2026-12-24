public import Cardinal

extension IETF.RFC.`5646`.Tag {

    public func truncated(to length: Cardinal) -> Self? {
        let limit = Int(clamping: length)
        guard value.utf8.count > limit else { return self }
        var subtags = value.split(separator: "-")
        var count = value.utf8.count
        while count > limit || subtags.last?.utf8.count == 1 {
            guard let last = subtags.popLast() else { return nil }
            count -= last.utf8.count + 1
        }
        do throws(IETF.RFC.`5646`.Error) {
            return try Self(subtags.joined(separator: "-"))
        } catch {
            return nil
        }
    }
}
