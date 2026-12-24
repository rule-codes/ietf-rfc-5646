import IETF_RFC_3339

extension Array where Element == IETF.RFC.`5646`.RecordJar.Field {

    func bodies(of name: String) -> [String] {
        compactMap { $0.name == name ? $0.body : nil }
    }

    func body(of name: String) throws(IETF.RFC.`5646`.Registry.Error) -> String? {
        let found = bodies(of: name)
        guard found.count <= 1 else {
            throw IETF.RFC.`5646`.Registry.Error.repeatedField(name)
        }
        return found.first
    }

    func required(_ name: String) throws(IETF.RFC.`5646`.Registry.Error) -> String {
        guard let found = try body(of: name) else {
            throw IETF.RFC.`5646`.Registry.Error.missingField(name)
        }
        return found
    }

    func date(of name: String) throws(IETF.RFC.`5646`.Registry.Error) -> IETF.RFC.`3339`.FullDate? {
        guard let text = try body(of: name) else { return nil }
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.FullDate(text)
        } catch {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: name, body: text)
        }
    }
}
