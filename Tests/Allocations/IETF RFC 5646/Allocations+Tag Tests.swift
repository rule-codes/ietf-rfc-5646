#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Collection
    import IETF_RFC_5646
    import ISO_3166_1
    import ISO_639
    import Parser
    import Testing

    extension Allocations {
        static let tagBytes = Array("en-Latn-US".utf8)
        static let tagInput = Collection.Slice.Bounded<UInt8>(Self.tagBytes)

        @Test
        func `Tag parse init by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.Parse.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`5646`.Tag.Parse<Collection.Slice.Bounded<UInt8>>())
            }
        }

        @Test
        func `Tag parse by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.Parse.parse(_:)", expected: 1) {
                var input = Self.tagInput
                Benchmark.consume(IETF.RFC.`5646`.Tag.Parse<Collection.Slice.Bounded<UInt8>>().parse(&input))
            }
        }

        @Test
        func `Tag init language region by hand`() {
            Self.record("IETF.RFC.`5646`.Tag.init(language:region:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`5646`.Tag(language: ISO.`639`.Alpha2.en, region: ISO.`3166`.`1`.Alpha2.au))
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
