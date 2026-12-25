public import IETF_RFC_3339

extension IETF.RFC.`5646` {

    public struct Extensions: Hashable, Sendable {

        public let fileDate: IETF.RFC.`3339`.FullDate?

        public let records: [Record]

        public init(fileDate: IETF.RFC.`3339`.FullDate? = nil, records: [Record]) {
            self.fileDate = fileDate
            self.records = records
        }

        public init(_ text: some StringProtocol) throws(IETF.RFC.`5646`.Registry.Error) {
            let jar: IETF.RFC.`5646`.RecordJar
            do throws(IETF.RFC.`5646`.RecordJar.Error) {
                jar = try IETF.RFC.`5646`.RecordJar(text)
            } catch {
                throw IETF.RFC.`5646`.Registry.Error.format(error)
            }
            var remaining = jar.records[...]
            var fileDate: IETF.RFC.`3339`.FullDate?
            if let first = remaining.first, first.bodies(of: "Identifier").isEmpty,
                let date = try first.date(of: "File-Date")
            {
                fileDate = date
                remaining = remaining.dropFirst()
            }
            var records: [Record] = []
            records.reserveCapacity(remaining.count)
            for fields in remaining {
                records.append(try Record(fields))
            }
            self.init(fileDate: fileDate, records: records)
        }
    }
}

extension IETF.RFC.`5646`.Extensions {

    public func record(identifier: Character) -> Record? {
        let sought = identifier.lowercased()
        return records.first { String($0.identifier) == sought }
    }
}

extension IETF.RFC.`5646`.Extensions: CustomStringConvertible {
    public var description: String {
        var written = records.map({ $0.fields })
        if let fileDate {
            written.insert(
                [IETF.RFC.`5646`.RecordJar.Field(unchecked: "File-Date", body: fileDate.description)],
                at: 0
            )
        }
        return IETF.RFC.`5646`.RecordJar(records: written).description
    }
}
