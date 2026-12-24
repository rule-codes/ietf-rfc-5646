extension IETF.RFC.`5646`.RecordJar {

    @frozen public struct Field: Hashable, Sendable {

        public let name: String

        public let body: String

        public init(name: String, body: String) throws(IETF.RFC.`5646`.RecordJar.Error) {
            guard Self.isName(name) else {
                throw IETF.RFC.`5646`.RecordJar.Error.invalidName(name)
            }
            guard body.utf8.allSatisfy({ $0 >= 0x20 }) else {
                throw IETF.RFC.`5646`.RecordJar.Error.invalidBody(body)
            }
            var units = body.utf8[...]
            while units.first == 0x20 {
                units = units.dropFirst()
            }
            while units.last == 0x20 {
                units = units.dropLast()
            }
            self.name = name
            self.body = String(decoding: units, as: UTF8.self)
        }
    }
}

extension IETF.RFC.`5646`.RecordJar.Field {

    init(unchecked name: String, body: String) {
        self.name = name
        self.body = body
    }

    private static func isName(_ name: String) -> Bool {
        let units = name.utf8
        func isAlphanumeric(_ byte: UInt8) -> Bool {
            (0x30...0x39).contains(byte) || (0x41...0x5A).contains(byte) || (0x61...0x7A).contains(byte)
        }
        guard let first = units.first, isAlphanumeric(first) else { return false }
        var last = first
        for byte in units {
            guard isAlphanumeric(byte) || byte == 0x2D || byte == 0x5F else { return false }
            last = byte
        }
        return isAlphanumeric(last) && units.count <= 70
    }

    private var words: [Substring] {
        var words: [Substring] = []
        let units = body.utf8
        var start = units.startIndex
        var previous: UInt8 = 0x20
        var index = units.startIndex
        while index < units.endIndex {
            let next = units.index(after: index)
            if units[index] == 0x20, previous != 0x20, next < units.endIndex, units[next] != 0x20 {
                words.append(body[start..<index])
                start = next
            }
            previous = units[index]
            index = next
        }
        if !body.isEmpty {
            words.append(body[start...])
        }
        return words
    }
}

extension IETF.RFC.`5646`.RecordJar.Field: CustomStringConvertible {

    public var description: String {
        let limit = IETF.RFC.`5646`.RecordJar.lineLimit
        let indent = "  "
        var text = ""
        var line = name + ":"
        var isLineEmpty = false

        func fold() {
            text += line
            text += "\r\n"
            line = indent
            isLineEmpty = true
        }

        for word in words {
            let separator = isLineEmpty ? "" : " "
            if line.utf8.count + separator.utf8.count + word.utf8.count <= limit {
                line += separator
                line += word
                isLineEmpty = false
            } else if indent.utf8.count + word.utf8.count <= limit {
                fold()
                line += word
                isLineEmpty = false
            } else {
                if line.utf8.count + separator.utf8.count < limit {
                    line += separator
                } else {
                    fold()
                }
                for character in word {
                    if !isLineEmpty, line.utf8.count + character.utf8.count > limit {
                        fold()
                    }
                    line.append(character)
                    isLineEmpty = false
                }
            }
        }
        text += line
        return text
    }
}
