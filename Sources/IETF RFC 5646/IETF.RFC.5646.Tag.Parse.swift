public import Parser

extension IETF.RFC.`5646`.Tag {

    @frozen public struct Parse<Input: Collection.Slice.`Protocol`>: Sendable
    where Input: Sendable, Input.Element == UInt8 {
        @inlinable
        public init() {}
    }
}

extension IETF.RFC.`5646`.Tag.Parse {
    public typealias Output = [Input]
}

extension IETF.RFC.`5646`.Tag.Parse: Parsing {

    public typealias Failure = Never
    public typealias Body = Never

    @inlinable
    public func parse(_ input: inout Input) -> Output {
        var subtags: [Input] = []
        subtags.reserveCapacity(Self.subtagCount(in: input))

        while input.startIndex < input.endIndex {

            let subtagStart = input.startIndex
            var idx = input.startIndex
            while idx < input.endIndex {
                let byte = input[idx]
                let isAlphaNum =
                    (byte >= 0x41 && byte <= 0x5A)
                    || (byte >= 0x61 && byte <= 0x7A)
                    || (byte >= 0x30 && byte <= 0x39)
                guard isAlphaNum else { break }
                input.formIndex(after: &idx)
            }

            guard idx > subtagStart else {
                break
            }
            subtags.append(input[subtagStart..<idx])

            guard idx < input.endIndex && input[idx] == 0x2D else {
                input = input[idx...]
                break
            }
            input.formIndex(after: &idx)
            input = input[idx...]
        }

        return subtags
    }
}

extension IETF.RFC.`5646`.Tag.Parse {
    @inlinable
    static func subtagCount(in input: Input) -> Int {
        var count = 1
        var idx = input.startIndex
        while idx < input.endIndex {
            let byte = input[idx]
            if byte == 0x2D {
                count += 1
            } else if !((byte >= 0x41 && byte <= 0x5A) || (byte >= 0x61 && byte <= 0x7A) || (byte >= 0x30 && byte <= 0x39)) {
                break
            }
            input.formIndex(after: &idx)
        }
        return count
    }
}
