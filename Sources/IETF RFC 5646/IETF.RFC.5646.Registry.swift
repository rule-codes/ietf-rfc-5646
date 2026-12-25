public import IETF_RFC_3339

extension IETF.RFC.`5646` {

    public struct Registry: Hashable, Sendable {

        public let fileDate: IETF.RFC.`3339`.FullDate

        public let records: [Record]

        public init(fileDate: IETF.RFC.`3339`.FullDate, records: [Record]) {
            self.fileDate = fileDate
            self.records = records
        }

        public init(_ text: some StringProtocol) throws(Error) {
            let jar: IETF.RFC.`5646`.RecordJar
            do throws(IETF.RFC.`5646`.RecordJar.Error) {
                jar = try IETF.RFC.`5646`.RecordJar(text)
            } catch {
                throw Error.format(error)
            }
            guard let first = jar.records.first, let fileDate = try first.date(of: "File-Date"),
                first.bodies(of: "Type").isEmpty
            else {
                throw Error.missingFileDate
            }
            var records: [Record] = []
            records.reserveCapacity(jar.records.count)
            for fields in jar.records.dropFirst() {
                records.append(try Record(fields))
            }
            self.init(fileDate: fileDate, records: records)
        }
    }
}

extension IETF.RFC.`5646`.Registry {

    public func record(_ kind: Kind, subtag: some StringProtocol) -> Record? {
        records.first { record in
            guard record.kind == kind, case .subtag(let subtags) = record.key else { return false }
            return subtags.contains(subtag)
        }
    }

    public func record(tag: some StringProtocol) -> Record? {
        let sought = tag.lowercased()
        return records.first { record in
            guard case .tag(let found) = record.key else { return false }
            return found.value.lowercased() == sought
        }
    }
}

extension IETF.RFC.`5646`.Registry: CustomStringConvertible {

    public var description: String {
        let date = IETF.RFC.`5646`.RecordJar.Field(unchecked: "File-Date", body: fileDate.description)
        return IETF.RFC.`5646`.RecordJar(records: [[date]] + records.map({ $0.fields })).description
    }
}
