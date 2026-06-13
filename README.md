# Universities Browser

A small iOS app that lists universities for a country (UAE), caches them locally, and shows a details screen for a selected item. Built with VIPER + Clean Architecture, fully modularized with local Swift packages.

## How to run

1. Open `UniversitiesBrowserApp.xcodeproj` in Xcode 15 or newer.
2. Select the `UniversitiesBrowserApp` scheme and an iOS 15.1+ simulator.
3. Run. No third-party dependencies, nothing to install.

To run the unit tests, run `./run-tests.sh` from the repo root. It executes each package's test suite on an iOS Simulator (override the device with `DESTINATION='platform=iOS Simulator,name=iPhone 15' ./run-tests.sh`). You can also run any individual package's tests from Xcode by selecting that package's scheme (e.g. `NetworkKit`) and pressing Cmd+U.

Note on test layout: the suites live inside their packages, so they run through the package schemes rather than the app scheme. The app scheme's Cmd+U covers the app target itself; the meaningful coverage is in the package suites driven by `run-tests.sh`.

Note: the API is plain HTTP, so the app declares an ATS exception for `universities.hipolabs.com` in `UniversitiesBrowserApp/Info.plist`.

## Modules

| Package | Responsibility |
|---|---|
| `DomainKit` | The `University` entity, the `UniversityRepository` protocol (plus `UniversitiesResult` / `DataOrigin`), and the `UniversityRefreshing` refresh contract. No dependencies — this is the contract every other module talks through. |
| `NetworkKit` | Generic HTTP layer: `Endpoint` request building, `HTTPClient` protocol, `URLSessionHTTPClient`, decoding helpers, typed `NetworkError`. Knows nothing about universities. |
| `PersistenceKit` | The data layer: Core Data stack (programmatic model), `UniversityStore` cache, the API DTO, and `DefaultUniversityRepository` which combines network + cache. |
| `CommonUI` | Shared SwiftUI states: `ErrorView` (with retry), `EmptyStateView`, `LoadingListView` (shimmer). Consumed by both features. |
| `ListingFeature` | Module A. VIPER module: SwiftUI list embedded in a `UIViewController` via `UIHostingController`. |
| `DetailsFeature` | Module B. VIPER module: SwiftUI content inside a `UIViewController`, with a UIKit `UIBarButtonItem` for Refresh. |

The app target is the composition root: `CompositionRoot.swift` builds the dependency graph and hands a `UINavigationController` to the scene, and `AppListingRouter.swift` is the concrete cross-feature router (the only place that imports both features — see the routing note below).

## Architecture

Each feature is a VIPER module:

- **View** — a SwiftUI view rendering the presenter's published state, hosted in a `UIViewController` through `UIHostingController`.
- **Presenter** — an `ObservableObject` bound to the view. The listing presenter exposes a single `State` enum (`loading / loaded / empty / failed`) as the only source of truth for the screen.
- **Interactor** — business logic; talks to `UniversityRepository` (protocol from `DomainKit`), never to NetworkKit or Core Data directly.
- **Router** — owns navigation via `UINavigationController` push/pop; no SwiftUI navigation. The Listing feature exposes only a `ListingRouting` protocol; the concrete `AppListingRouter` lives in the app target, so the features stay decoupled (Listing doesn't import Details). The Details push is performed there; the Details back navigation uses the standard navigation-bar back button.
- **Entity** — `University` in `DomainKit`, passed by value across module boundaries.

### Data flow

1. Listing loads via `repository.loadUniversities` — network-first; a successful fetch refreshes the cache.
2. If the network fails, the repository falls back to cached data (the list shows an "offline" banner). If the cache is also empty, the shared `ErrorView` appears with a retry button.
3. Tapping a row pushes Details. The selected `University` is passed across packages — Details makes no API call.
4. **Refresh on Details:** Details only knows a `UniversityRefreshing` protocol (defined in `DomainKit`). The listing interactor conforms to it, so pressing Refresh triggers a new API request on the listing side, updates the cache, updates the listing screen state, and returns the updated item for Details to render. Details stays unaware of the network layer.

### Concurrency

`async/await` end to end for network and database access; presenters are `@MainActor`, so all UI state mutations happen on the main actor. Combine is used in `DetailsViewController` to bind the refresh-in-flight state to the navigation bar (button ↔ spinner).

## Trade-offs

- **Core Data with a programmatic model.** Avoids shipping an `.xcdatamodeld` resource inside the package and keeps the schema visible in code review. The trade-off is no Xcode model editor; for a single entity that costs nothing.
- **Repository lives in `PersistenceKit`.** The brief puts "caching repositories" there, so `PersistenceKit` depends on `NetworkKit` and acts as the full data layer. A stricter split would extract a separate `DataKit`, at the price of a seventh package for one type.
- **Cross-feature navigation lives in the composition root.** Rather than have `ListingFeature` depend on `DetailsFeature`, Listing exposes a `ListingRouting` protocol and the app target's `AppListingRouter` builds and pushes Details. The features stay siblings that only depend downward on `DomainKit`/`CommonUI`. The cost is a little more wiring in the app target; the benefit is that the features compile and test in isolation with no horizontal coupling.
- **Replace-all cache strategy.** Refresh atomically replaces the cached set for a country (delete + insert in one background-context save) instead of diffing by unique constraint. With ~70 records this is simpler and preserves API ordering via a `sortIndex`.
- **Cache write failures don't fail a load.** If the fetch succeeds but the save fails, the user still gets fresh data; only offline support degrades.
- **Refresh failures on Details keep the current data** and show an inline notice rather than wiping the screen.

## Testing

Run everything with `./run-tests.sh` (see "How to run"). Suites:

- `NetworkKitTests` — request building/encoding, status-code validation, and error mapping via a `URLProtocol` stub.
- `PersistenceKitTests` — DTO decoding (including the API's `state-province` hyphenated key), cache round-trips against an in-memory store, and the repository's fallback rules.
- `ListingFeatureTests` — presenter state transitions for every screen state, routing, and the cross-screen refresh path (Details → listing interactor → listing state update).
- `DetailsFeatureTests` — refresh success, item-disappeared, and failure behaviour.
