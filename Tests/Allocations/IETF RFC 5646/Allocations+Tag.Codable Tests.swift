#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import IETF_RFC_5646
    import Testing

    extension Allocations {
        static let tag = try! IETF.RFC.`5646`.Tag("en-US")
        static let encodedTag = try! JSONEncoder().encode(Self.tag)

        @Test
        func `Tag encode by hand`() {
            let encoder = JSONEncoder()
            Self.record("IETF.RFC.`5646`.Tag.encode(to:)", expected: 4) {
                Benchmark.consume(try? encoder.encode(Self.tag))
            }
        }

        @Test
        func `Tag decode by hand`() {
            let decoder = JSONDecoder()
            Self.record("IETF.RFC.`5646`.Tag.init(from:)", expected: 6) {
                Benchmark.consume(try? decoder.decode(IETF.RFC.`5646`.Tag.self, from: Self.encodedTag))
            }
        }
    }
#endif
