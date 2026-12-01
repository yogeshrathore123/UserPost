# Senior iOS Developer Interview Guide: Banking and Enterprise Apps

This guide combines the architecture used in the `UserPost` project with the requirements commonly discussed in senior iOS interviews at banks and large IT companies.

## How to use this guide

For every answer:

1. Explain the principle or trade-off.
2. Connect it to a real banking scenario.
3. Reference the relevant `UserPost` implementation.
4. Mention testing, security, observability, or recovery where relevant.

## 1. Swift and iOS fundamentals

### 1. Explain this project's architecture.

**Answer:** The app uses Clean Architecture with MVVM at the presentation boundary.

- The View renders `PostListViewModel.state`.
- The ViewModel calls `FetchPostsUseCase`.
- The use case depends on `PostRepository`.
- `RemotePostRepository` calls `HTTPClient`.
- `URLSessionHTTPClient` performs networking.
- `PostDTO` maps JSON to the domain `Post` entity.

Dependency construction occurs in `AppDependancyContainer`, so the rest of the app depends on protocols instead of concrete implementations.

In a banking app, the same structure could isolate account, transfer, card, customer, and payment features while keeping their domain rules independent from SwiftUI and networking.

### 2. What is MVVM and how does this project implement it?

**Answer:** MVVM separates presentation state and actions from view construction.

`PostListViewModel` owns `ViewState`, calls the use case, and exposes `retry()`. `PostListView` observes the view model and switches rendering between loading, loaded, empty, and failed states. The model is the `Post` domain entity.

For banking, I would use one view model per screen or flow and keep account-transfer rules in use cases or domain services. The View should not perform validation, API mapping, or business calculations.

### 3. Why use protocols for repositories and HTTP clients?

**Answer:** Protocols provide substitutability and testability. `PostRepositoryStub`, `FetchPostsUseCaseStub`, and `HTTPClientSpy` demonstrate this project pattern.

They allow unit tests to run without a server and allow the application to replace URLSession or a remote API without changing high-level code. In banking, the same benefit supports mock backends, sandbox gateways, feature-specific implementations, and migration from legacy APIs.

### 4. Where is SOLID demonstrated?

**Answer:**

- **S:** Each class and struct has a focused responsibility.
- **O:** Shared endpoint/HTTP infrastructure can be reused without modification.
- **L:** Any protocol implementation with the correct contract is substitutable.
- **I:** Repository, use-case, and HTTP protocols expose only required operations.
- **D:** The domain and view model depend on abstractions, while `AppDependancyContainer` selects implementations.

I would avoid forcing SOLID into every small utility. It is most valuable around volatile boundaries such as authentication, networking, storage, and banking gateway integrations.

### 5. What is the difference between `struct` and `class` here?

**Answer:** `struct` is used for DTOs, entities, use cases, repositories, and immutable value models. `class` is used where observable lifetime or shared mutable state is required, such as `PostListViewModel` and `AppDependancyContainer`.

In Swift 6-style concurrency, immutable value types and `Sendable` declarations reduce accidental shared mutable state. Classes should own clearly defined resources or lifetimes.

### 6. Explain `@MainActor` and Swift concurrency.

**Answer:** `PostListViewModel` is `@MainActor`, ensuring state changes happen on the main thread and UI consumers receive predictable updates. `URLSessionHTTPClient.request()` uses async networking and decoding.

For banking flows, I keep cryptographic operations and UI updates appropriately isolated. CPU-heavy parsing or image/PDF processing should move off the main actor. UI updates must return to `@MainActor`.

### 7. What is structured concurrency?

**Answer:** Structured concurrency expresses child tasks inside a task scope so cancellation and lifetime are predictable. SwiftUI `.task` automatically starts work when a view appears and cancels it when the view disappears.

In this project, `.task(id: viewModel.reloadID)` restarts loading after retry. In a banking app, I would cancel abandoned account searches, stop stale results when a screen closes, and use `TaskGroup` only for genuinely parallel independent operations.

### 8. What are `Sendable` and data races?

**Answer:** `Sendable` tells the compiler that a value can move safely across concurrency domains. `Post`, `PostDTO`, `Endpoint`, and `HTTPClient` use concurrency-aware declarations in this project.

A senior developer avoids `@unchecked Sendable` unless it wraps thread-safe state and documents why the compiler cannot prove safety. Banking apps must be especially careful with mutable session and token state.

## 2. Networking and API design

### 9. How does the HTTP client handle a request?

**Answer:** `URLSessionHTTPClient` creates a request from `Endpoint`, calls `URLSession`, validates an `HTTPURLResponse`, rejects non-2xx status codes, and decodes generic `Decodable` data. `NetworkError` converts failures into typed application errors.

In banking, I would add correlation IDs, TLS validation, certificate or pinning policy where approved, request tracing, retry budgets, timeouts, and environment-specific configuration.

### 10. How should banking APIs handle retries?

**Answer:** Retry only safe operations or explicitly idempotent operations. A GET account-list request can be retried with a bounded exponential-backoff policy. A transfer or payment should use an idempotency key and be reconciled, never blindly retried.

Retries should:

- Have a maximum attempt count.
- Respect server `Retry-After` values.
- Re-run only on transient status codes or network failures.
- Avoid retrying validation, authentication, or non-transient errors.
- Be logged without exposing secrets or account data.

### 11. How would you prevent duplicate bank transfers?

**Answer:** Generate a client idempotency key per transfer intent, persist it locally, and send it in the request. The backend must also enforce idempotency and return the same operation result for repeated requests.

Use a state machine such as `draft -> validating -> submitted -> pending -> completed/failed`. Disable duplicate submission, but allow reconciliation after process termination or network loss. Never infer success from a dropped connection; query the operation status or backend receipt.

### 12. How should HTTP status codes and errors be handled?

**Answer:** Transport failure is different from HTTP failure, validation failure, authentication failure, and business-rule rejection.

The app should show safe, actionable messages and preserve technical details for secure logs. Examples:

- `401`: refresh session or require authentication.
- `403`: show authorization failure.
- `409`: reconcile the business conflict.
- `422`: display field-specific validation.
- `429`: respect retry delay.
- `5xx`: offer retry and track incident correlation ID.

Never expose stack traces or sensitive backend details in the UI.

### 13. How would you secure API communication?

**Answer:** Enforce ATS/TLS, validate certificates, rotate credentials, use OAuth/OIDC and short-lived tokens, and use mutual TLS or certificate pinning only when the security architecture requires it. Pinning has operational risk and needs a backup certificate strategy.

The app should never hardcode secrets, API keys, passwords, or signing keys. Mobile secrets are discoverable. Sensitive operations should use server-issued credentials and device attestation where approved.

### 14. How does this project protect domain entities from API changes?

**Answer:** `PostDTO` mirrors API JSON, while `Post` represents the domain. `toDomain()` maps DTO data to the entity.

In banking, changing field names or response shapes would affect the DTO mapper and repository, not account or transfer use cases. This is especially useful when multiple APIs feed a shared account model.

### 15. How would you implement offline support?

**Answer:** Introduce a cache-aware repository implementation behind `PostRepository`. A clean data layer could use DTOs or local models for disk storage and expose domain entities upward.

For read-only account data, show cached data with freshness metadata and synchronize in the background. For writes, use an outbox and idempotency keys. The UI should state whether balances are cached or live and prevent actions when required server validation cannot occur.

### 16. How would you handle JWT or session tokens?

**Answer:** Store short-lived access tokens in the iOS Keychain, never plain `UserDefaults`. Keep refresh tokens where policy allows, use Keychain access-control settings, and support secure logout and key rotation.

The app should refresh tokens through a dedicated session/auth service. Expiration, token revocation, and token refresh races must be handled consistently. A 401 from one request should trigger one refresh, not multiple simultaneous refreshes.

## 3. State management and SwiftUI

### 17. Explain `ViewState`.

**Answer:** `ViewState<Value>` is a generic state machine with idle, loading, loaded, and failed cases. It prevents unrelated booleans such as `isLoading`, `hasError`, and `hasData` from conflicting.

In banking, I would use more explicit states for flows that require several outcomes, such as `draft`, `validating`, `pendingVerification`, `awaitingApproval`, `completed`, and `failed`.

### 18. How does SwiftUI observation work in this project?

**Answer:** `@Observable` makes view-model properties observable, and `@Bindable` enables SwiftUI to bind to them. Changing `reloadID` or `state` updates dependent view content.

The state should remain immutable from the view. `private(set)` in `PostListViewModel` demonstrates this. The view sends actions and does not directly mutate domain state.

### 19. How would you manage large lists efficiently?

**Answer:** Use `List`, stable IDs, row memoization, diffable data or snapshots where needed, and avoid expensive formatting or calculations in `body`. Download only required fields and paginate or use incremental loading.

For transactions, split work across pages, add a stable cursor, preserve scroll position, and cache content carefully. Never format currency or account numbers in an unreviewed ad hoc manner.

### 20. How do you pass data through navigation?

**Answer:** `PostDetailView` receives the already-fetched `Post` domain entity through a `NavigationLink`. This avoids an extra request and keeps navigation simple.

For a large banking flow, I would use a route or coordinator and pass immutable identifiers or validated view models. I would not pass Keychain tokens or raw account credentials through navigation state.

### 21. How would you build a reusable design system?

**Answer:** Create shared tokens and components for typography, colors, buttons, text fields, loading states, alerts, and accessibility. Components should expose semantic inputs and callbacks rather than feature-specific API models.

In banking, consistent components reduce accessibility defects and provide approved patterns for disclosures, consent, secure input, and confirmation.

## 4. Banking domain and security

### 22. How would you design an account balance feature?

**Answer:** Define domain entities and use cases such as `FetchAccountsUseCase` and `FetchBalanceUseCase`. Use an account repository that supports local cache and remote refresh.

Display the balance, currency, freshness timestamp, and account mask. Do not log or expose full account numbers. The app must clearly distinguish available balance, ledger balance, and pending transactions. Sensitive operations require re-authentication and session validation.

### 23. How should money values be represented?

**Answer:** Do not represent monetary amounts as binary `Double` values. Use `Decimal`, integer minor units, or a vetted money library with a currency and scale.

Parse API values with strict validation. Perform and verify rounding on the server and according to applicable policy. Display localized currency using `FormatStyle` or `NumberFormatter`, but keep domain calculations deterministic.

### 24. How would you implement PCI and sensitive-card handling?

**Answer:** Minimize sensitive data in the app and use approved payment SDKs or a backend tokenization flow. Store only masked card metadata locally. Never store CVV, PIN, full PAN, or security information in logs or analytics.

For card entry, disable screenshots where required, validate secure keyboard behavior, redact UI and logs, and follow PCI scope, KYC/AML, and banking security policies.

### 25. How do you protect personally identifiable information?

**Answer:** Classify data, minimize collection, mask account identifiers, encrypt at rest, restrict logging, and define retention/deletion behavior. Use `Keychain` for secrets and protected files or approved data protection APIs for sensitive documents.

Analytics should use consented, pseudonymous events. Log operation names and correlation IDs, not customer names, account numbers, PINs, or full request bodies.

### 26. How would you design logout and session timeout?

**Answer:** Logout must clear in-memory state, auth tokens, cached customer data, pending secure actions, and push/analytics associations according to policy. Terminate remote sessions and revoke refresh tokens.

Session timeout should warn before expiration where approved, preserve a non-sensitive draft if policy allows, and require reauthentication for actions. `UIApplication` backgrounding and biometric changes must also be considered.

### 27. How should biometric authentication be used?

**Answer:** Biometrics should be used as a convenience and approved local authentication factor, not as the sole server authentication mechanism. LocalAuthentication unlocks access to a securely stored credential or starts a stronger server session.

Handle `LAError` states, passcode fallback, repeated failure, lockout, device enrollment changes, and no-secret-present scenarios. Return to an explicit secure state after biometric changes.

### 28. How would you prevent screenshots or screen recording of sensitive content?

**Answer:** Use privacy overlays, secure text-entry behavior, or platform protections approved for the application. Android and iOS requirements differ; iOS can use scene/background privacy patterns and platform APIs.

Policy should determine whether blocking is needed. Some operations require watermarking, redaction, or server-side document protections rather than relying only on client controls.

### 29. What is deep-link security for banking?

**Answer:** Validate the deep-link scheme, exact host/path, account context, required session state, and server-issued one-time parameters. Never trust a customer ID or transfer amount from an unverified link.

Reject ambiguous or expired links, require reauthentication for high-risk actions, and route untrusted links through a secure login and confirmation flow.

### 30. How do you handle app transport and jailbreak detection?

**Answer:** App transport security is the baseline. Certificate trust, pinning, and jailbreak detection must be risk-based and agreed with security teams. Detection can provide defense in depth but is not a substitute for server security.

Account for false positives and recovery flows. Sensitive operations should be protected by server-side authorization and cryptographic controls.

## 5. Testing and quality

### 31. What testing strategy should a banking app use?

**Answer:** Use unit, integration, UI, snapshot, contract, accessibility, and non-functional testing.

- Unit test use cases and money/validation rules.
- Integration test HTTP and repository boundaries.
- Contract test API schemas.
- UI test critical journeys.
- Snapshot test approved layouts.
- Test accessibility and localization.
- Test cancellation, retry, timeout, offline mode, and recovery.

This project already demonstrates HTTP, DTO, use-case, view-model, and view testing at separate boundaries.

### 32. Explain the test doubles used in this project.

**Answer:** `HTTPClientSpy` captures requested endpoints and supplies JSON. `PostRepositoryStub` provides repository results. `FetchPostsUseCaseStub` controls use-case responses. `URLProtocolStub` intercepts URLSession traffic.

I would use stubs for deterministic values and spies only when interaction is under test. Prefer fakes for more complete behavior. Keep test doubles out of production targets.

### 33. How would you test a money transfer?

**Answer:** Test valid and invalid amounts, currency mismatches, account eligibility, fees, rounding, insufficient funds, duplicate submission, idempotency, cancellation, timeout, 5xx response, session expiration, and final reconciliation.

Use a fake bank gateway and contract tests. Test UI and domain independently, and verify that a confirmed transfer cannot be submitted twice.

### 34. How would you test offline and retry behavior?

**Answer:** Stub network failures, status codes, slow responses, cancellation, and corrupted response data. Test the loading-to-success and loading-to-failure transitions and retry restart behavior.

For writes, test app termination, process restart, operation pending, server confirmation, outbox replay, and duplicate responses.

### 35. How do you prevent flaky async tests?

**Answer:** Inject clocks, schedulers, URL sessions, and continuations instead of sleeping. Use XCTest expectations or async tests, isolate shared state, reset URLProtocol stubs, and avoid relying on wall-clock timing.

The project resets `URLProtocolStub` in tear-down and makes test boundaries deterministic.

### 36. How would you improve test coverage without chasing 100%?

**Answer:** Focus on critical risk and branch coverage. Banking priorities include authentication, authorization, money calculations, idempotency, retry, encryption, and compliance workflows.

Coverage is not a quality metric by itself. Pair it with mutation testing, critical journey tests, API contract tests, and code review.

## 6. Architecture and scalability

### 37. How would you scale this architecture across a large banking team?

**Answer:** Split features into modules or Swift Packages, establish shared Core, DesignSystem, Networking, Analytics, and Security modules, and assign clear ownership.

Each feature should expose a public interface and implement domain/use-case/repository boundaries. Keep cross-feature dependencies limited. Use the composition root to assemble features and enforce API ownership through code review and build rules.

### 38. What would you change before production?

**Answer:** Add centralized networking configuration, authentication, certificate policy, retry and timeout policy, structured logging, crash-free monitoring, telemetry redaction, cache policy, feature flags, API contract tests, and documented error taxonomy.

I would also improve the `AppDependancyContainer` spelling and make implementation dependencies injectable for authentication and observability. The app should have environment-specific base URLs and secrets through a secure build pipeline.

### 39. How would you implement feature modules?

**Answer:** Create modules for Account, Transfer, Cards, Auth, SharedCore, DesignSystem, and Analytics. Use public protocols or a navigation coordinator to connect modules.

Avoid shared mutable singletons. Use dependency injection and explicit route definitions. Preserve one-way dependencies from features to core modules.

### 40. How would you migrate a legacy UIKit monolith?

**Answer:** Start with the composition root and extract one feature at a time. Wrap legacy services behind protocols, introduce SwiftUI-only screens through `UIHostingController`, and gradually migrate navigation.

Establish characterization tests before refactoring. Maintain behavior and data contracts until the new implementation is proven. Use feature flags and phased rollout.

### 41. How would you design a modular app for multiple brands?

**Answer:** Separate business rules from branding. Inject theme, configuration, legal copy, feature availability, endpoint environment, and approved localization into the composition root.

Keep compliance and money rules consistent; themes and local API services may vary. Module boundaries should prevent a brand configuration from changing core security or business behavior.

## 7. Release, DevOps, and observability

### 42. How would you implement CI/CD for this app?

**Answer:** CI should lint, build, unit test, UI test in controlled simulators, run security and dependency checks, and validate generated artifacts. CD should sign securely, distribute through TestFlight or an enterprise system, and require approval for production.

Use environment-specific configurations, dependency lockfiles, reproducible builds, and restricted signing credentials.

### 43. What observability is required for a banking app?

**Answer:** Collect crash reports, non-sensitive screen/flow events, latency, error categories, and correlation IDs. Use privacy-preserving IDs and consent.

Dashboard metrics should include login success, API failure, payment initiation, pending payment count, reconciliation completion, crash-free sessions, and accessibility regressions. Never log personal data or secrets.

### 44. How do feature flags help banking releases?

**Answer:** Feature flags allow gradual rollout and emergency disablement. They can control UI, endpoints, or experimental flows, but critical security controls must not become remotely disabled in a way that weakens policy.

Flags should be evaluated server-side for security-sensitive features, measured through telemetry, and removed after rollout.

### 45. How would you handle backward-compatible API changes?

**Answer:** Add optional fields, version APIs, avoid repurposing existing fields, and deploy API and app changes using compatible sequencing. The DTO mapper should tolerate additive fields and validate required fields.

If the API contract changes, run contract tests before release and maintain old app support until the required minimum version is satisfied.

### 46. How would you perform a phased rollout?

**Answer:** Use internal, beta, limited production, and broad release phases. Define rollback, kill-switch, error-budget, and reconciliation criteria.

For transfers or onboarding, monitor conversion and failure rates by segment. Avoid exposing customer-sensitive details in rollout dashboards.

## 8. Accessibility and localization

### 47. How do you make a banking app accessible?

**Answer:** Add semantic labels, traits, Dynamic Type support, VoiceOver headings, sufficient contrast, keyboard navigation, and large hit areas. Announce loading and result changes appropriately.

Test with screen readers and automated/accessibility inspections. Avoid relying on color alone for success or failure. Money, account, and transaction values need unambiguous spoken labels.

### 48. How should currency and localized text be handled?

**Answer:** Store canonical currency and locale data, and format only at presentation boundaries. Support right-to-left layouts, decimal separators, date formats, and locale-specific number formats.

The domain model should retain exact values and currency; the view must not convert or truncate them.

### 49. How do you test accessibility regressions?

**Answer:** Combine VoiceOver, Switch Control, Dynamic Type, and contrast checks with UI and snapshot tests. Verify that custom controls expose correct roles and values.

For XCUITest, assert accessibility identifiers and labels, but do not treat a string-only assertion as proof of a usable accessible experience.

## 9. Common leadership scenarios

### 50. A transfer occasionally appears duplicated after the app loses connectivity. What do you do?

**Answer:** Establish an idempotency key when the transfer intent is created, persist it, and associate it with the operation state. Submit with the key and reconcile pending operations through a server status endpoint.

Show `pending` rather than `successful` unless a final server receipt exists. Prevent repeated submission, retain audit events, and alert if reconciliation exceeds an SLA. Never call a payment endpoint repeatedly without the idempotency contract.

### 51. Production crashes are increasing after an SDK update. How do you respond?

**Answer:** Stop the rollout, correlate crash symbols and affected versions, determine whether it is causally linked to the SDK, and use a rollback or kill switch where safe.

Add regression tests and validate symbolicated crash reports. Review dependency policy and release gates, then perform a limited re-release with monitoring.

### 52. Security asks you to implement certificate pinning two days before release.

**Answer:** I would avoid an unsafe last-minute implementation. First confirm the security threat model, certificate ownership, renewal process, fallback policy, and server rotation plan.

Validate pinning through staging and supported certificate rotation scenarios. Add a recovery mechanism and deployment rollback plan. The threat model and operational burden should be reviewed before release.

### 53. Product asks for faster delivery using fewer architecture boundaries.

**Answer:** I would explain the cost of an accelerated implementation and propose an MVP boundary that protects the highest-risk areas. At minimum, isolate authentication, networking, money calculations, and repositories behind testable interfaces.

Avoid a full rewrite, but establish only the boundaries that are likely to change or require independent testing. Record trade-offs and schedule technical debt repayment.

### 54. You are asked to review another senior engineer's PR.

**Answer:** I would review behavior, security, concurrency, testability, API contracts, accessibility, and observability before style. I would ask whether the change handles failure, cancellation, offline mode, data redaction, and retry.

For banking, I would specifically check idempotency, financial precision, authorization, and customer data handling. Feedback should be actionable and separated from blockers versus improvements.

### 55. How do you explain a technical outage to a non-technical executive?

**Answer:** State customer impact, scope, current status, known cause or leading hypothesis, mitigation, recovery, and next update time. Avoid speculative root-cause claims.

Include regulatory or operational escalation when relevant. Follow up with a verified timeline, root-cause analysis, action owners, deadlines, and recurrence-prevention measures.

## 10. Project-to-interview talking points

Use these concise examples in interviews:

| Project implementation | Banking interview example |
|---|---|
| `PostListViewModel.state` | Model loading, loaded, empty, pending, and failed states for an accounts screen |
| `FetchPostsUseCase` | Fetch or submit account and transfer operations with domain rules |
| `PostRepository` | Abstract remote, cache, and mock account repositories |
| `PostDTO` | Separate API schemas from account and transaction domain entities |
| `HTTPClient` | Centralize authentication, TLS, retry, correlation IDs, and error mapping |
| `AppDependancyContainer` | Composition root for environment, auth, storage, and feature dependencies |
| `NetworkError` | Map transport, API, validation, and authorization failures safely |
| `URLProtocolStub` | Test HTTP status, malformed JSON, transport errors, and timeout behavior |
| `.task(id:)` | Cancel stale requests and restart a banking flow after retry |
| `@Observable` | Efficiently update balance and transaction screen state |

## 11. Final senior-level interview checklist

- [ ] Can explain one dependency and why it is abstracted.
- [ ] Can explain the difference between a domain entity and a DTO.
- [ ] Can explain cancellation and retry in Swift concurrency.
- [ ] Can explain idempotency for financial operations.
- [ ] Can explain money representation and currency formatting.
- [ ] Can explain token storage and session refresh.
- [ ] Can explain secure logging and PII redaction.
- [ ] Can explain offline reads and writes.
- [ ] Can explain API contract and backward compatibility.
- [ ] Can explain accessibility and localization.
- [ ] Can explain CI/CD and phased release.
- [ ] Can explain a production incident and its prevention.
- [ ] Can explain when Clean Architecture is worth the cost.
- [ ] Can explain trade-offs instead of using patterns as dogma.
