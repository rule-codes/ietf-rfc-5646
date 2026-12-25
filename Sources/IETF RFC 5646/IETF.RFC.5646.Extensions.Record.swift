public import IETF_RFC_3339
public import IETF_RFC_3986
public import IETF_RFC_5321

extension IETF.RFC.`5646`.Extensions {

    public struct Record: Hashable, Sendable {

        public let identifier: Character

        public let description: String

        public let comments: String?

        public let added: IETF.RFC.`3339`.FullDate

        public let rfc: String

        public let authority: String

        public let contactEmail: IETF.RFC.`5321`.EmailAddress

        public let mailingList: String

        public let url: IETF.RFC.`3986`.URI

        public init(
            identifier: Character,
            description: String,
            comments: String? = nil,
            added: IETF.RFC.`3339`.FullDate,
            rfc: String,
            authority: String,
            contactEmail: IETF.RFC.`5321`.EmailAddress,
            mailingList: String,
            url: IETF.RFC.`3986`.URI
        ) throws(IETF.RFC.`5646`.Registry.Error) {
            let singleton = identifier.lowercased()
            guard identifier.isASCII, identifier.isLetter || identifier.isNumber, singleton != "x",
                let lowercased = singleton.first
            else {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Identifier", body: String(identifier))
            }
            let bodies = [
                ("Description", description), ("Comments", comments), ("RFC", rfc), ("Authority", authority),
                ("Mailing_List", mailingList),
            ]
            for (field, body) in bodies {
                guard let body else { continue }
                guard !body.isEmpty, body.utf8.first != 0x20, body.utf8.last != 0x20,
                    body.utf8.allSatisfy({ $0 >= 0x20 })
                else {
                    throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: field, body: body)
                }
            }
            guard contactEmail.displayName == nil else {
                throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Contact_Email", body: contactEmail.description)
            }
            self.identifier = lowercased
            self.description = description
            self.comments = comments
            self.added = added
            self.rfc = rfc
            self.authority = authority
            self.contactEmail = contactEmail
            self.mailingList = mailingList
            self.url = url
        }
    }
}

extension IETF.RFC.`5646`.Extensions.Record {

    public init(_ fields: [IETF.RFC.`5646`.RecordJar.Field]) throws(IETF.RFC.`5646`.Registry.Error) {
        let identifier = try fields.required("Identifier")
        guard identifier.count == 1, let singleton = identifier.first else {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Identifier", body: identifier)
        }
        guard let added = try fields.date(of: "Added") else {
            throw IETF.RFC.`5646`.Registry.Error.missingField("Added")
        }
        func unspaced(_ name: String) throws(IETF.RFC.`5646`.Registry.Error) -> String {
            try fields.required(name).split(separator: " ").joined()
        }
        let address = try unspaced("Contact_Email")
        let contactEmail: IETF.RFC.`5321`.EmailAddress
        do throws(IETF.RFC.`5321`.EmailAddress.Error) {
            contactEmail = try IETF.RFC.`5321`.EmailAddress(address)
        } catch {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "Contact_Email", body: address)
        }
        let location = try unspaced("URL")
        let url: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            url = try IETF.RFC.`3986`.URI(location)
        } catch {
            throw IETF.RFC.`5646`.Registry.Error.invalidValue(field: "URL", body: location)
        }
        try self.init(
            identifier: singleton,
            description: try fields.required("Description"),
            comments: try fields.body(of: "Comments"),
            added: added,
            rfc: try fields.required("RFC"),
            authority: try fields.required("Authority"),
            contactEmail: contactEmail,
            mailingList: try unspaced("Mailing_List"),
            url: url
        )
    }

    public var fields: [IETF.RFC.`5646`.RecordJar.Field] {
        var fields: [IETF.RFC.`5646`.RecordJar.Field] = []
        fields.reserveCapacity(9)
        func append(_ name: String, _ body: String) {
            fields.append(IETF.RFC.`5646`.RecordJar.Field(unchecked: name, body: body))
        }
        append("Identifier", String(identifier))
        append("Description", description)
        if let comments {
            append("Comments", comments)
        }
        append("Added", added.description)
        append("RFC", rfc)
        append("Authority", authority)
        append("Contact_Email", contactEmail.address)
        append("Mailing_List", mailingList)
        append("URL", url.value)
        return fields
    }
}
