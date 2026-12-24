extension IETF.RFC.`5646`.Tag {

    public var unlisted: [String] {
        var result: [String] = []
        if case .other(let code) = script {
            result.append(code.value)
        }
        if case .other(let code) = region, !code.isReserved {
            result.append(code.value)
        }
        return result
    }
}
