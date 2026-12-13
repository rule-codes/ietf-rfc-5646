#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import IETF_RFC_5646
    import Testing

    extension Allocations {
        @Test
        func `Tag encode by hand`() throws {
            let tag = try IETF.RFC.`5646`.Tag("en-US")
            let encoder = JSONEncoder()
            Self.record("IETF.RFC.`5646`.Tag.encode(to:)", expected: 4) {
                do { Benchmark.consume(try encoder.encode(tag)) } catch {}
            }
        }

        @Test
        func `Tag decode by hand`() throws {
            let encodedTag = try JSONEncoder().encode(IETF.RFC.`5646`.Tag("en-US"))
            let decoder = JSONDecoder()
            Self.record("IETF.RFC.`5646`.Tag.init(from:)", expected: 6) {
                do { Benchmark.consume(try decoder.decode(IETF.RFC.`5646`.Tag.self, from: encodedTag)) } catch {}
            }
        }
    }
#endif
