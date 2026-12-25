#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3339
    import IETF_RFC_5646
    import Testing

    extension Allocations {
        static let registryText = """
            File-Date: 2004-06-28
            %%
            Type: language
            Subtag: en
            Description: English
            Added: 2004-06-28
            Suppress-Script: Latn
            """

        static func registry() throws -> IETF.RFC.`5646`.Registry {
            try IETF.RFC.`5646`.Registry(Self.registryText)
        }

        @Test
        func `Registry init by hand`() throws {
            let registry = try Self.registry()
            Self.record("IETF.RFC.`5646`.Registry.init(fileDate:records:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`5646`.Registry(fileDate: registry.fileDate, records: registry.records))
            }
        }

        @Test
        func `Registry record by subtag by hand`() throws {
            let registry = try Self.registry()
            Self.record("IETF.RFC.`5646`.Registry.record(_:subtag:)", expected: 0) {
                Benchmark.consume(registry.record(.language, subtag: "en"))
            }
        }

        @Test
        func `Registry record by tag by hand`() throws {
            let registry = try Self.registry()
            Self.record("IETF.RFC.`5646`.Registry.record(tag:)", expected: 0) {
                Benchmark.consume(registry.record(tag: "i-klingon"))
            }
        }

        @Test
        func `Registry description by hand`() throws {
            let registry = try Self.registry()
            Self.record("IETF.RFC.`5646`.Registry.description", expected: 16) {
                Benchmark.consume(registry.description)
            }
        }

        @Test
        func `Registry Record fields by hand`() throws {
            let record = try #require(try Self.registry().records.first)
            Self.record("IETF.RFC.`5646`.Registry.Record.fields", expected: 1) {
                Benchmark.consume(record.fields)
            }
        }

        @Test
        func `Registry canonical by hand`() throws {
            let registry = try Self.registry()
            let tag = try IETF.RFC.`5646`.Tag("en-US")
            Self.record("IETF.RFC.`5646`.Registry.canonical(_:)", expected: 2) {
                do { Benchmark.consume(try registry.canonical(tag)) } catch {}
            }
        }

        @Test
        func `Registry extended form by hand`() throws {
            let registry = try Self.registry()
            let tag = try IETF.RFC.`5646`.Tag("en-US")
            Self.record("IETF.RFC.`5646`.Registry.extendedForm(_:)", expected: 2) {
                do { Benchmark.consume(try registry.extendedForm(tag)) } catch {}
            }
        }

        @Test
        func `Registry invalidities by hand`() throws {
            let registry = try Self.registry()
            let tag = try IETF.RFC.`5646`.Tag("en")
            Self.record("IETF.RFC.`5646`.Registry.invalidities(of:)", expected: 1) {
                Benchmark.consume(registry.invalidities(of: tag))
            }
        }

        @Test
        func `Registry reordering variants by hand`() throws {
            let registry = try Self.registry()
            let tag = try IETF.RFC.`5646`.Tag("sl-rozaj-biske")
            Self.record("IETF.RFC.`5646`.Registry.reorderingVariants(_:)", expected: 2) {
                Benchmark.consume(registry.reorderingVariants(tag))
            }
        }

        @Test
        func `Registry has suppressed script by hand`() throws {
            let registry = try Self.registry()
            let tag = try IETF.RFC.`5646`.Tag("en-Latn")
            Self.record("IETF.RFC.`5646`.Registry.hasSuppressedScript(_:)", expected: 0) {
                Benchmark.consume(registry.hasSuppressedScript(tag))
            }
        }

        @Test
        func `Registry removing suppressed script by hand`() throws {
            let registry = try Self.registry()
            let tag = try IETF.RFC.`5646`.Tag("en-Latn")
            Self.record("IETF.RFC.`5646`.Registry.removingSuppressedScript(_:)", expected: 1) {
                Benchmark.consume(registry.removingSuppressedScript(tag))
            }
        }
    }
#endif
