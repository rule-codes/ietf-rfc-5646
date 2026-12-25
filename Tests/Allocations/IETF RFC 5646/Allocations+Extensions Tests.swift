#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3339
    import IETF_RFC_3986
    import IETF_RFC_5321
    import IETF_RFC_5646
    import Testing

    extension Allocations {
        static func extensions() throws -> IETF.RFC.`5646`.Extensions {
            try IETF.RFC.`5646`.Extensions(
                """
                %%
                Identifier: r
                Description: An example extension
                Added: 2004-06-28
                RFC: 0000
                Authority: Example authority
                Contact_Email: contact@example.org
                Mailing_List: list@example.org
                URL: https://example.org/registry
                %%
                """
            )
        }

        @Test
        func `Extensions init by hand`() throws {
            let extensions = try Self.extensions()
            Self.record("IETF.RFC.`5646`.Extensions.init(fileDate:records:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`5646`.Extensions(records: extensions.records))
            }
        }

        @Test
        func `Extensions record by hand`() throws {
            let extensions = try Self.extensions()
            Self.record("IETF.RFC.`5646`.Extensions.record(identifier:)", expected: 0) {
                Benchmark.consume(extensions.record(identifier: "r"))
            }
        }

        @Test
        func `Extensions description by hand`() throws {
            let extensions = try Self.extensions()
            Self.record("IETF.RFC.`5646`.Extensions.description", expected: 24) {
                Benchmark.consume(extensions.description)
            }
        }

        @Test
        func `Extensions Record init by hand`() throws {
            let record = try #require(try Self.extensions().records.first)
            Self.record(
                "IETF.RFC.`5646`.Extensions.Record.init(identifier:description:comments:added:rfc:authority:contactEmail:mailingList:url:)",
                expected: 0
            ) {
                do {
                    Benchmark.consume(
                        try IETF.RFC.`5646`.Extensions.Record(
                            identifier: record.identifier,
                            description: record.description,
                            added: record.added,
                            rfc: record.rfc,
                            authority: record.authority,
                            contactEmail: record.contactEmail,
                            mailingList: record.mailingList,
                            url: record.url
                        )
                    )
                } catch {}
            }
        }

        @Test
        func `Extensions Record fields by hand`() throws {
            let record = try #require(try Self.extensions().records.first)
            Self.record("IETF.RFC.`5646`.Extensions.Record.fields", expected: 2) {
                Benchmark.consume(record.fields)
            }
        }
    }
#endif
