public import Cardinal

extension IETF.RFC.`5646`.Tag {

    public func truncated(to length: Cardinal) -> Self? {
        let limit = Int(clamping: length)
        guard value.utf8.count > limit else { return self }
        var head = Substring(value)
        while head.utf8.count > limit || head.utf8.suffix(2).first == UInt8(ascii: "-") {
            guard let hyphen = head.lastIndex(of: "-") else { return nil }
            head = head[..<hyphen]
        }
        do throws(IETF.RFC.`5646`.Error) {
            return try Self(String(head))
        } catch {
            return nil
        }
    }
}
