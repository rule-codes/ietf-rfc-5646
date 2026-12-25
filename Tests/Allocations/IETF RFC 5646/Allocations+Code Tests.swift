#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_5646
    import Testing

    extension Allocations {
        @Test
        func `Language Code description by hand`() throws {
            let code = try IETF.RFC.`5646`.Tag.Language.Code("tlh")
            Self.record("IETF.RFC.`5646`.Tag.Language.Code.description", expected: 0) {
                Benchmark.consume(code.description)
            }
        }

        @Test
        func `Region Code is reserved by hand`() throws {
            let code = try IETF.RFC.`5646`.Tag.Region.Code("ZZ")
            Self.record("IETF.RFC.`5646`.Tag.Region.Code.isReserved", expected: 0) {
                Benchmark.consume(code.isReserved)
            }
        }

        @Test
        func `Region Code description by hand`() throws {
            let code = try IETF.RFC.`5646`.Tag.Region.Code("ZZ")
            Self.record("IETF.RFC.`5646`.Tag.Region.Code.description", expected: 0) {
                Benchmark.consume(code.description)
            }
        }

        @Test
        func `Script Code description by hand`() throws {
            let code = try IETF.RFC.`5646`.Tag.Script.Code("Latn")
            Self.record("IETF.RFC.`5646`.Tag.Script.Code.description", expected: 0) {
                Benchmark.consume(code.description)
            }
        }
    }
#endif
