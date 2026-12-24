# ietf-rfc-5646

Use this package when you need to check, store or compare a language tag such as en-US or zh-Hans-CN, or to validate and canonicalize it against a language subtag registry that you give.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5646", branch: "main")`
- `.product(name: "IETF RFC 5646", package: "ietf-rfc-5646")`

## Products

- `IETF RFC 5646` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5646

- `IETF.RFC.5646` (enum)
- `IETF.RFC.5646.Error` (enum)
- `IETF.RFC.5646.Extensions` (struct)
- `IETF.RFC.5646.Extensions.Record` (struct)
- `IETF.RFC.5646.Parse` (enum)
- `IETF.RFC.5646.RecordJar` (struct)
- `IETF.RFC.5646.RecordJar.Error` (enum)
- `IETF.RFC.5646.RecordJar.Field` (struct)
- `IETF.RFC.5646.Registry` (struct)
- `IETF.RFC.5646.Registry.Error` (enum)
- `IETF.RFC.5646.Registry.Invalidity` (enum)
- `IETF.RFC.5646.Registry.Kind` (enum)
- `IETF.RFC.5646.Registry.Record` (struct)
- `IETF.RFC.5646.Registry.Record.Key` (enum)
- `IETF.RFC.5646.Registry.Scope` (enum)
- `IETF.RFC.5646.Registry.Subtags` (struct)
- `IETF.RFC.5646.Tag` (struct)
- `IETF.RFC.5646.Tag.Extension` (struct)
- `IETF.RFC.5646.Tag.Grandfathered` (enum)
- `IETF.RFC.5646.Tag.Language` (enum)
- `IETF.RFC.5646.Tag.Language.Code` (struct)
- `IETF.RFC.5646.Tag.Parse` (struct)
- `IETF.RFC.5646.Tag.Parse.Body` (typealias)
- `IETF.RFC.5646.Tag.Parse.Failure` (typealias)
- `IETF.RFC.5646.Tag.Parse.Output` (typealias)
- `IETF.RFC.5646.Tag.Region` (enum)
- `IETF.RFC.5646.Tag.Region.Area` (struct)
- `IETF.RFC.5646.Tag.Region.Code` (struct)
- `IETF.RFC.5646.Tag.Script` (enum)
- `IETF.RFC.5646.Tag.Script.Code` (struct)

## Left out

- How subtags are registered and the registry is kept (3.2 to 3.6, 3.8, 5, Appendix B, errata 8711 and 8712): work of the reviewer and of IANA that code cannot carry out.
- The contents of the language subtag registry: they belong to a package of their own under the publisher IANA, which does not exist yet. A caller gives the registry's text.
- The duties of authors of an extension (3.7): advice to authors of RFCs.
- Validity of the subtags inside an extension (2.2.6 rule 4, the last condition of 2.2.9): it belongs to a package for the RFC that defines the extension, and there is none.
- Matching and lookup (RFC 4647), and whether a variant or extended language fits one of its `Prefix` fields, which uses Extended Filtering: [ietf-rfc-4647](https://github.com/rule-codes/ietf-rfc-4647).
- The code lists: [iso-639](https://github.com/rule-codes/iso-639), [iso-15924](https://github.com/rule-codes/iso-15924) and [iso-3166-1](https://github.com/rule-codes/iso-3166-1). iso-639 holds parts 1 and 2 only, so a code such as `cmn` or `yue` is read as `Language.other`.
- Which tag to choose and what it means (4.1, 4.1.1, 4.1.2, 4.2, 4.3, 4.6), but for the order of variants, `Suppress-Script` and `Prefix`: advice to people. The registry does not say which variant is the more significant (4.1 rule 6), so variants that no `Prefix` relates are put in alphabetical order.
- Buffer sizes (4.4.1): advice to protocols; this package sets no limit.
- Security and character sets (6 and 7), but for the ASCII rule: advice to applications.
- The language tag syntax of RFC 3066 (Figure 2 in 2.2.9): obsolete.

Where 2.2.9 does not say how a tag of only private use meets its second condition, this package reads it as valid, as 2.2.7 rule 4 allows such a tag.
