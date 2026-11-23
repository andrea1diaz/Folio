import ReadiumShared

/// Lets a publication cross to a background task. Readium's publication is only read through its async services, which it
/// built for use off the main thread, but the type itself is not marked Sendable.
nonisolated struct PublicationBox: @unchecked Sendable {
    let value: Publication

    init(_ publication: Publication) {
        value = publication
    }
}
