# ietf-rfc-9114

An independent implementation of IETF RFC 9114. Not affiliated with, endorsed by or certified by the IETF.

RFC 9114: HTTP/3, as far as a message and its errors go.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9114", branch: "main")`
- `.product(name: "IETF RFC 9114", package: "ietf-rfc-9114")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 9114` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9114

- `IETF.RFC.9114` (enum)
- `IETF.RFC.9114.Error` (struct)
- `IETF.RFC.9114.Error.Code` (struct)
- `IETF.RFC.9114.Field` (enum)
- `IETF.RFC.9114.Field.Section` (struct)
