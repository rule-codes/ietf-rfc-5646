extension IETF.RFC.`5646` {

    @frozen public struct RecordJar: Hashable {

        public var records: [[Field]]

        public init(records: [[Field]]) {
            self.records = records
        }

        public init(_ text: some StringProtocol) throws(Error) {
            var records: [[Field]] = []
            var record: [Field] = []
            var name: String?
            var body = ""
            func endField() throws(Error) {
                guard let ended = name else { return }
                record.append(try Field(name: ended, body: body))
                name = nil
                body = ""
            }

            var rest = Substring(String(text)).utf8
            var number = 0
            while !rest.isEmpty {
                let end = rest.firstIndex(of: 0x0A)
                let raw = rest[..<(end ?? rest.endIndex)]
                rest = rest[(end.map { rest.index(after: $0) } ?? rest.endIndex)...]
                number += 1
                let line = String(decoding: raw.last == 0x0D ? raw.dropLast() : raw, as: UTF8.self)
                if line.utf8.elementsEqual("%%".utf8) {
                    try endField()
                    if !record.isEmpty {
                        records.append(record)
                        record = []
                    }
                } else if line.utf8.first == 0x20 {
                    guard name != nil else { throw Error.invalidLine(number) }
                    let part = Self.trimmed(line[...])
                    guard !part.isEmpty else { continue }
                    if !body.isEmpty {
                        body += " "
                    }
                    body += part
                } else {
                    try endField()
                    guard let colon = line.utf8.firstIndex(of: 0x3A) else {
                        throw Error.invalidLine(number)
                    }
                    name = Self.trimmed(line[..<colon])
                    body = Self.trimmed(line[line.utf8.index(after: colon)...])
                }
            }
            try endField()
            if !record.isEmpty {
                records.append(record)
            }
            self.records = records
        }
    }
}

extension IETF.RFC.`5646`.RecordJar {

    public static var lineLimit: Int { 72 }

    private static func trimmed(_ text: Substring) -> String {
        var units = text.utf8[...]
        while units.first == 0x20 {
            units = units.dropFirst()
        }
        while units.last == 0x20 {
            units = units.dropLast()
        }
        return String(decoding: units, as: UTF8.self)
    }
}

extension IETF.RFC.`5646`.RecordJar: CustomStringConvertible {

    public var description: String {
        var text = ""
        for (index, record) in records.enumerated() {
            if index > 0 {
                text += "%%\r\n"
            }
            for field in record {
                text += field.description
                text += "\r\n"
            }
        }
        return text
    }
}
