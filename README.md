# UserPost

UserPost is a SwiftUI iOS sample app that downloads posts from JSONPlaceholder and presents them in a clean, navigable list. It demonstrates **MVVM**, **Clean Architecture**, **SOLID principles**, Swift concurrency, the Observation framework, dependency injection, and testable network code.

## What the app does

1. Launches from `UserPostApp`.
2. Creates dependencies in `AppDependancyContainer`.
3. Loads posts from `https://jsonplaceholder.typicode.com/posts`.
4. Displays a loading state, an error state with retry, an empty state, or the loaded list.
5. Opens a post detail screen when a row is selected.
6. Sorts posts by ID inside the use case, so this rule is separate from networking and UI code.

## Architecture overview

The project follows Clean Architecture while using MVVM for the presentation layer:

```text
SwiftUI View
    |
    | observes state and sends actions
    v
PostListViewModel
    |
    | depends on the use-case abstraction
    v
FetchPostsUseCase
    |
    | depends on the repository abstraction
    v
PostRepository
    |
    | implemented by the remote repository
    v
RemotePostRepository
    |
    | depends on the HTTP abstraction
    v
HTTPClient
    |
    v
URLSessionHTTPClient
```

Dependencies point inward. UI and data implementations do not reach into domain entities or business rules directly; they depend on protocols and domain models.

### App and presentation

| File | Responsibility |
|---|---|
| `UserPostApp.swift` | Application entry point. Creates the composition root and starts the window. |
| `AppDependancyContainer.swift` | Composition root. Constructs concrete repositories, use cases, and the view model. |
| `ContentView.swift` | Owns the root `PostListViewModel` with `@State`. |
| `PostListViewModel.swift` | Presentation state and user actions for the post list. |
| `ViewState.swift` | Reusable state machine: idle, loading, loaded, or failed. |
| `PostListView.swift` | Renders content according to the view model state. |
| `PostRowView.swift` | Renders one post in the list. |
| `PostDetailView.swift` | Renders the selected post details. |
| `ErrorStateView.swift` | Shared error UI with a retry button. |

The view model uses Swift's `@Observable` macro and is isolated to `@MainActor`. The view uses `@Bindable` and observes changes in the view model. `PostListView` starts loading with `.task(id:)`; changing `reloadID` cancels the existing task and starts loading again for retries.

### Domain layer

| File | Responsibility |
|---|---|
| `Post.swift` | Framework-independent domain entity. |
| `PostRepository.swift` | Repository contract used by the domain layer. |
| `FetchPostsUseCase.swift` | Fetches posts and applies the business rule that they are ordered by ascending ID. |

The domain layer knows nothing about SwiftUI, URLSession, JSONPlaceholder, or JSON decoding.

### Data layer

| File | Responsibility |
|---|---|
| `PostDTO.swift` | API-shaped JSON model. It maps to the domain `Post` entity. |
| `PostEndPoint.swift` | Declares the JSONPlaceholder posts endpoint and HTTP method. |
| `RemotePostRepository.swift` | Retrieves DTOs and converts them to domain entities. |

Keeping `PostDTO` separate from `Post` prevents API field or decoding changes from spreading into the domain and presentation layers.

### Core networking

| File | Responsibility |
|---|---|
| `Endpoint.swift` | Endpoint contract and shared URLRequest construction. |
| `HTTPClient.swift` | HTTP transport abstraction and URLSession implementation. |
| `NetworkError.swift` | Typed network and decoding errors with localized messages. |

The HTTP client validates the HTTP response, checks status codes, and decodes generic `Decodable` types. It runs network and decoding work off the main actor through structured Swift concurrency.

## SOLID principles

| Principle | How it is applied |
|---|---|
| **Single Responsibility** | Views render UI, the view model coordinates presentation state, use cases contain application actions, repositories coordinate data access, and DTOs represent API data. |
| **Open/Closed** | Features can add endpoint values or endpoint implementations without rewriting the shared request and HTTP infrastructure. |
| **Liskov Substitution** | Any implementation of `HTTPClient`, `PostRepository`, or `FetchPostsUseCase` can replace the production implementation when it satisfies the protocol contract. |
| **Interface Segregation** | Protocols are small and role-specific: `Endpoint`, `HTTPClient`, `PostRepository`, and `FetchPostsUseCase` expose only what their consumers need. |
| **Dependency Inversion** | High-level code depends on protocols and domain entities. The composition root selects concrete implementations such as `URLSessionHTTPClient` and `RemotePostRepository`. |

SOLID is supported by protocols rather than subclasses. This makes both `URLSessionHTTPClient` and the app's use cases replaceable in tests.

## MVVM and clean architecture in practice

### MVVM responsibilities

- **Model:** `Post` is the domain entity.
- **View:** SwiftUI views display state and provide controls.
- **ViewModel:** `PostListViewModel` owns the screen state and executes the fetch use case.

The view model exposes `state` as `.idle`, `.loading`, `.loaded([Post])`, or `.failed(String)`. It does not contain SwiftUI view construction. Views switch on the state and decide what to render.

### Clean architecture boundaries

The request moves inward and outward through these boundaries:

```text
PostListView
  -> PostListViewModel.loadPosts()
  -> DefaultFetchPostUseCase.excute()
  -> RemotePostRepository.fetchPosts()
  -> URLSessionHTTPClient.request()
  -> JSONPlaceholder

JSON data
  -> PostDTO
  -> Post
  -> [Post] loaded state
  -> PostListView
```

This separation gives each part one reason to change:

- Change UI styling: edit presentation views.
- Change sorting or another app rule: edit the use case.
- Change API mapping: edit DTO mapping or the remote repository.
- Change URL/session behavior: edit the core HTTP implementation.
- Replace the network source: provide another `PostRepository` implementation.

## Step-by-step request flow

### 1. Application startup

`UserPostApp` creates `AppDependancyContainer`, then passes it to `ContentView`.

### 2. Dependency construction

`AppDependancyContainer.makePostListViewModel()` creates:

1. `URLSessionHTTPClient`
2. `RemotePostRepository`
3. `DefaultFetchPostUseCase`
4. `PostListViewModel`

This is the composition root: the app wires concrete types once instead of scattering construction throughout feature code.

### 3. Initial UI load

`PostListView` attaches `.task(id: viewModel.reloadID)`. Its task calls `viewModel.loadPosts()`.

The view model sets:

```swift
state = .loading
```

The SwiftUI view then displays `ProgressView`.

### 4. Use case execution

`loadPosts()` calls the `FetchPostsUseCase` protocol. The default implementation asks `PostRepository` to fetch posts, then sorts them by `id`.

### 5. Remote repository mapping

`RemotePostRepository` uses `HTTPClient.request()` to decode `[PostDTO]`. Each DTO is converted into a domain `Post` using `toDomain()`.

### 6. HTTP request

`URLSessionHTTPClient` builds a request from `PostEndPoint.posts`.

- Base URL: `https://jsonplaceholder.typicode.com`
- Path: `/posts`
- Method: `GET`
- Accept header: `application/json`

It confirms that the response is an HTTP response, validates the status code, and decodes the JSON.

### 7. Success or failure state

On success:

```swift
state = .loaded(posts)
```

The list, empty state, or detail navigation is rendered.

On failure:

```swift
state = .failed(error.localizedDescription)
```

The error view displays a retry button. Tapping retry increments `reloadID`, retriggering `.task(id:)`.

## Error handling

`NetworkError` handles invalid responses, non-2xx status codes, decoding failures, invalid URLs, and empty data. Its `LocalizedError` implementation supplies user-facing messages.

The presentation layer stores the error message in `ViewState.failed`. It does not expose low-level networking types to the views.

## Testing

Tests are split by architecture layer:

| Area | Coverage |
|---|---|
| Core | HTTP request construction, status validation, JSON decoding, transport errors, network errors |
| Data | Endpoint URL/method, DTO mapping, repository error propagation |
| Domain | Use-case sorting behavior |
| Presentation | View model states, retry behavior, SwiftUI rendering |
| UI | Launch and basic interface smoke tests |

Protocol-based test doubles isolate dependencies:

- `HTTPClientSpy` verifies HTTP client behavior.
- `PostRepositoryStub` supplies deterministic repository results.
- `FetchPostsUseCaseStub` controls use-case results and records execution.
- `URLProtocolStub` intercepts URLSession traffic in unit tests.

## Test and run commands

Open the project:

```bash
cd UserPost
open UserPost.xcodeproj
```

Run unit and UI tests from Xcode with **Product > Test**, or use the shared scheme:

```bash
xcodebuild test \
  -project UserPost/UserPost.xcodeproj \
  -scheme UserPost \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Use an available simulator name from Xcode if `iPhone 16` is not installed.

## Project structure

```text
UserPost/
├── App/
│   └── AppDependancyContainer.swift
├── Core/
│   └── Networking/
│       ├── Endpoint.swift
│       ├── HTTPClient.swift
│       └── NetworkError.swift
├── Data/
│   ├── DTOs/PostDTO.swift
│   ├── EndPoints/PostEndPoint.swift
│   └── Repositories/RemotePostRepository.swift
├── Domain/
│   ├── Entities/Post.swift
│   ├── Repositories/PostRepository.swift
│   └── UseCases/FetchPostsUseCase.swift
└── Presentation/
    ├── Common/
    ├── View/
    └── ViewModel/
```

## Design and implementation choices

- **SwiftUI:** Declarative UI and navigation.
- **NavigationStack:** Type-safe navigation from list rows to details.
- **@Observable:** Efficient observation for SwiftUI view model updates.
- **@MainActor:** Keeps screen state mutations and UI work on the main actor.
- **async/await:** Simplifies sequential network and decoding work.
- **Generics:** `HTTPClient.request()` supports any `Decodable & Sendable` response type.
- **Sendable:** Data types and networking abstractions follow Swift concurrency safety.
- **Dependency injection:** The composition root injects dependencies into view models and repositories.
- **Protocol abstractions:** Core and data behavior can be substituted or mocked.
- **Typed state:** A shared enum prevents invalid combinations of loading, success, and error UI.

## Extending the app

To add another feature:

1. Create a domain entity.
2. Define repository and use-case protocols.
3. Add DTO, endpoint, and remote repository implementations.
4. Create a feature view model and SwiftUI views.
5. Register concrete dependencies in `AppDependancyContainer`.
6. Add unit tests at each boundary.

To add caching or persistence, add a concrete repository implementation that satisfies `PostRepository` and inject it through the composition root. The use case and presentation code would not need to change.

## Interview preparation

For senior iOS interview preparation focused on banking and enterprise applications, see [Senior iOS Banking Interview Questions and Answers](./Senior_iOS_Banking_Interview_QA.md).
