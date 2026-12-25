public import IETF_RFC_3339

extension IETF.RFC.`5646`.Registry.Record {

    public init(_ fields: [IETF.RFC.`5646`.RecordJar.Field]) throws(IETF.RFC.`5646`.Registry.Error) {
        let type = try fields.required("Type")
        guard let kind = IETF.RFC.`5646`.Registry.Kind(rawValue: type) else {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Type", body: type)
        }
        guard fields.bodies(of: "File-Date").isEmpty else {
            throw IETF.RFC.`5646`.Registry.Error.disallowedField("File-Date", kind)
        }
        guard let added = try fields.date(of: "Added") else {
            throw IETF.RFC.`5646`.Registry.Error.missingField("Added")
        }

        var prefixes: [IETF.RFC.`5646`.Tag] = []
        let bodies = fields.bodies(of: "Prefix")
        prefixes.reserveCapacity(bodies.count)
        for body in bodies {
            prefixes.append(try Self.tag(body, field: "Prefix"))
        }

        var scope: IETF.RFC.`5646`.Registry.Scope?
        if let body = try fields.body(of: "Scope") {
            guard let found = IETF.RFC.`5646`.Registry.Scope(rawValue: body), found != .individual else {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Scope", body: body)
            }
            scope = found
        }

        var suppressScript: IETF.RFC.`5646`.Tag.Script.Code?
        if let body = try fields.body(of: "Suppress-Script") {
            do throws(IETF.RFC.`5646`.Error) {
                suppressScript = try IETF.RFC.`5646`.Tag.Script.Code(body)
            } catch {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Suppress-Script", body: body)
            }
        }

        var macrolanguage: IETF.RFC.`5646`.Tag.Language.Code?
        if let body = try fields.body(of: "Macrolanguage") {
            do throws(IETF.RFC.`5646`.Error) {
                macrolanguage = try IETF.RFC.`5646`.Tag.Language.Code(body)
            } catch {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Macrolanguage", body: body)
            }
        }

        try self.init(
            kind: kind,
            key: try Self.key(fields, kind: kind),
            descriptions: fields.bodies(of: "Description"),
            added: added,
            deprecated: try fields.date(of: "Deprecated"),
            preferredValue: try fields.body(of: "Preferred-Value"),
            prefixes: prefixes,
            suppressScript: suppressScript,
            macrolanguage: macrolanguage,
            scope: scope,
            comments: fields.bodies(of: "Comments")
        )
    }

    public var fields: [IETF.RFC.`5646`.RecordJar.Field] {
        var fields: [IETF.RFC.`5646`.RecordJar.Field] = []
        fields.reserveCapacity(8 + descriptions.count + prefixes.count + comments.count)
        func append(_ name: String, _ body: String?) {
            guard let body else { return }
            fields.append(IETF.RFC.`5646`.RecordJar.Field(unchecked: name, body: body))
        }
        append("Type", kind.rawValue)
        switch key {
        case .subtag(let subtags): append("Subtag", subtags.description)
        case .tag(let tag): append("Tag", tag.value)
        }
        for description in descriptions {
            append("Description", description)
        }
        append("Added", added.description)
        append("Deprecated", deprecated?.description)
        append("Preferred-Value", preferredValue)
        for prefix in prefixes {
            append("Prefix", prefix.value)
        }
        append("Suppress-Script", suppressScript?.value)
        append("Macrolanguage", macrolanguage?.value)
        if let scope, scope != .individual {
            append("Scope", scope.rawValue)
        }
        for comment in comments {
            append("Comments", comment)
        }
        return fields
    }

    private static func key(
        _ fields: [IETF.RFC.`5646`.RecordJar.Field],
        kind: IETF.RFC.`5646`.Registry.Kind
    ) throws(IETF.RFC.`5646`.Registry.Error) -> Key {
        let subtag = try fields.body(of: "Subtag")
        let tag = try fields.body(of: "Tag")
        switch kind {
        case .language, .extlang, .script, .region, .variant:
            guard tag == nil else {
                throw IETF.RFC.`5646`.Registry.Error.disallowedField("Tag", kind)
            }
            guard let subtag else {
                throw IETF.RFC.`5646`.Registry.Error.missingField("Subtag")
            }
            return .subtag(try IETF.RFC.`5646`.Registry.Subtags(subtag))

        case .grandfathered, .redundant:
            guard subtag == nil else {
                throw IETF.RFC.`5646`.Registry.Error.disallowedField("Subtag", kind)
            }
            guard let tag else {
                throw IETF.RFC.`5646`.Registry.Error.missingField("Tag")
            }
            return .tag(try Self.tag(tag, field: "Tag"))
        }
    }

    private static func tag(
        _ body: String,
        field: String
    ) throws(IETF.RFC.`5646`.Registry.Error) -> IETF.RFC.`5646`.Tag {
        do throws(IETF.RFC.`5646`.Error) {
            return try IETF.RFC.`5646`.Tag(body)
        } catch {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: field, body: body)
        }
    }
}
