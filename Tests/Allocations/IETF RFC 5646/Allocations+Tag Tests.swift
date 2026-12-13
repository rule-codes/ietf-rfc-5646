#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Collection
    import IETF_RFC_5646
    import Index
    import Iterator
    import Ordinal
    import ISO_3166
    import ISO_639
    import Parser
    import Testing

    struct TagBytes: Sendable {
        let bytes: [UInt8]
        let start: Int
        let end: Int
    }

    extension TagBytes: Collection.`Protocol` {
        typealias Element = UInt8

        var startIndex: Index::Index<UInt8> { Index::Index<UInt8>(_unchecked: Ordinal::Ordinal(UInt(start))) }

        var endIndex: Index::Index<UInt8> { Index::Index<UInt8>(_unchecked: Ordinal::Ordinal(UInt(end))) }

        subscript(_ position: Index::Index<UInt8>) -> UInt8 { bytes[Int(bitPattern: position.underlying)] }

        func index(after i: Index::Index<UInt8>) -> Index::Index<UInt8> { i.successor.saturating() }

        @_lifetime(borrow self)
        borrowing func makeIterator() -> Iterator::Iterator.Chunk<UInt8> {
            Iterator::Iterator.Chunk(bytes.span.extracting(start..<end))
        }
    }

    extension TagBytes: Collection.Slice.`Protocol` {
        subscript(bounds: Range<Index::Index<UInt8>>) -> Self {
            Self(
                bytes: bytes,
                start: Int(bitPattern: bounds.lowerBound.underlying),
                end: Int(bitPattern: bounds.upperBound.underlying)
            )
        }
    }

    extension Allocations {
        static let tagBytes = Array("en-Latn-US".utf8)
        static let tagInput = TagBytes(bytes: Self.tagBytes, start: 0, end: Self.tagBytes.count)

        @Test
        func `Tag parse init by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.Parse.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`5646`.Tag.Parse<TagBytes>())
            }
        }

        @Test
        func `Tag parse by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.Parse.parse(_:)", expected: 1) {
                var input = Self.tagInput
                Benchmark.consume(IETF.RFC.`5646`.Tag.Parse<TagBytes>().parse(&input))
            }
        }

        @Test
        func `Tag init language region by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.init(language:region:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`5646`.Tag(language: ISO.`639`.Alpha2.en, region: ISO.`3166`.Alpha2.au))
            }
        }

        @Test
        func `Tag region area description by hand`() throws {
            let area = try IETF.RFC.`5646`.Tag.Region.Area("419")
            Self.record("IETF.RFC.`5646`.Tag.Region.Area.description", expected: 0) {
                Benchmark.consume(area.description)
            }
        }

        @Test
        func `Tag region area init by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.Region.Area.init(_:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`5646`.Tag.Region.Area("419")) } catch {}
            }
        }

        @Test
        func `Tag init by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.init(_:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`5646`.Tag("en-Latn-US")) } catch {}
            }
        }
    }
#endif
