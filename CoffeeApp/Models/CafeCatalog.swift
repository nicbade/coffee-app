import Foundation
import Observation

/// Nearby cafés from the map, so a review can pick one.
@MainActor
@Observable
final class CafeCatalog {
    var cafes: [Cafe] = []
}
