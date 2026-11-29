# Flutter Senior Developer Code Standards

## Code conventions, architecture principles, and refactoring rules

> **Purpose:** Use this document as a practical engineering standard
> when writing, reviewing, or refactoring Flutter/Dart code. It is
> designed for production applications and senior-level code reviews.
>
> **How to apply it:** Prefer the rules below by default. Use
> engineering judgment where a rule is explicitly marked as a guideline
> rather than an absolute. Do not introduce abstraction, complexity, or
> dependencies just to satisfy a rule.

------------------------------------------------------------------------

## 1. Core engineering principles

1.  **Optimize for readability first.** Code is read and maintained far
    more often than it is written.
2.  **Prefer simple solutions.** Do not add layers, patterns, generics,
    or abstractions without a concrete benefit.
3.  **Keep responsibilities focused.** A class, function, or widget
    should have one clear reason to change.
4.  **Make dependencies explicit.** Avoid hidden global state, service
    locators scattered through the code, and implicit coupling.
5.  **Prefer composition over inheritance.** Compose widgets and
    services from smaller collaborators rather than building deep class
    hierarchies.
6.  **Program to stable contracts.** Depend on abstractions at
    architectural boundaries where doing so improves testability or
    replaceability.
7.  **Avoid premature optimization.** Measure performance before adding
    caches, custom render objects, or complicated state mechanisms.
8.  **Make invalid states difficult to represent.** Use types,
    constructors, and explicit state models instead of loosely related
    nullable fields and booleans.
9.  **Keep business rules independent of Flutter UI.** Domain decisions
    should not require a `BuildContext` or a widget tree.
10. **Be consistent.** A consistent codebase is easier to navigate than
    one with many competing styles.

## 2. Dart language and general code conventions

11. Follow the official Dart style guide and run `dart format` at 80
    columns. `analysis_options.yaml` sets `formatter.page_width: 80`, and
    the editor formats Dart files on save.
12. Enable and respect strict analysis. Fix analyzer warnings rather
    than suppressing them casually.
13. Prefer `final` for local variables and fields that are not
    reassigned.
14. Use `const` constructors and values wherever possible.
15. Prefer immutable data models. Make fields `final` and avoid mutation
    after construction.
16. Use named parameters for functions with multiple arguments,
    especially when arguments have the same type or are not
    self-explanatory.
17. Use required named parameters for values that must always be
    supplied.
18. Keep functions small and focused. Extract logic when it improves
    naming, comprehension, reuse, or testing---not merely to reduce line
    count.
19. Avoid boolean parameters when they make calls unclear. Prefer a
    named option, enum, or separate intention-revealing method.
20. Avoid magic numbers and strings. Promote meaningful values to named
    constants or configuration.
21. Use enums or sealed types for a fixed set of alternatives instead of
    string literals.
22. Avoid `dynamic`. Use concrete types, generics, or `Object?` with
    explicit type checks when necessary.
23. Avoid `!` (null assertion) as a routine escape hatch. Model
    nullability correctly and handle absent values explicitly.
24. Do not use `late` unless initialization genuinely must be deferred
    and its lifecycle is guaranteed.
25. Avoid deeply nested conditionals. Use guard clauses and early
    returns where they make control flow clearer.
26. Avoid duplicate logic. Extract shared behavior only when the
    abstraction has a clear name and stable meaning.
27. Do not create utility classes containing unrelated static methods.
    Group utilities by cohesive responsibility.
28. Prefer expressive names over comments that explain unclear code.
29. Comments should explain **why**, constraints, or non-obvious
    decisions---not narrate what the code visibly does.
30. Remove dead code, unused imports, commented-out implementations, and
    obsolete TODOs. Track meaningful future work in an issue.

## 3. Naming conventions

31. Use `UpperCamelCase` for types, enums, and extensions.
32. Use `lowerCamelCase` for variables, parameters, methods, and enum
    values.
33. Use `snake_case.dart` for file names.
34. Name booleans as questions or states: `isLoading`, `hasPermission`,
    `canSubmit`.
35. Use verbs for actions: `loadProfile`, `refreshFeed`, `submitOrder`.
36. Use nouns for data and concepts: `UserProfile`, `OrderRepository`,
    `PaymentStatus`.
37. Avoid vague names such as `data`, `result`, `manager`, `helper`,
    `common`, or `utils` when a more precise name is possible.
38. Avoid unexplained abbreviations. Use common domain abbreviations
    consistently.
39. Keep names aligned with the domain language used by product and
    backend contracts.
40. Do not encode types redundantly in names (`userString`, `itemsList`)
    unless it materially improves clarity.

## 4. Widget design and composition

41. **Prefer dedicated widget classes for substantial or reusable UI.**
    A separate widget provides a clear name, a focused responsibility,
    and an independent rebuild boundary.
42. **Do not treat "never return a Widget from a function" as an
    absolute rule.** A short local helper can be appropriate for a tiny,
    one-off piece of UI. Prefer a widget class when the UI is
    substantial, reused, configurable, stateful, or deserves its own
    tests.
43. Avoid turning a large `build()` method into a chain of many private
    methods that all return widgets. This can obscure the widget tree
    and does not create the same clear component boundary as a widget
    class.
44. Keep `build()` declarative. It should describe the UI, not perform
    business logic, network calls, persistence, or complex
    transformations.
45. Never trigger side effects directly from `build()`. Builds may run
    frequently.
46. Keep widgets as stateless as possible. Use `StatelessWidget` unless
    the widget itself owns ephemeral UI state or lifecycle behavior.
47. Keep a widget's responsibility narrow. Split a widget when it has
    multiple independent sections, complex conditional branches, or
    unrelated state.
48. Extract repeated UI into reusable widgets when the repeated
    structure has a meaningful concept---not just because two snippets
    happen to look similar.
49. Prefer composition and small widgets over giant configurable widgets
    with many flags.
50. Avoid passing many unrelated parameters through multiple widget
    layers. Consider a cohesive view model, a smaller component
    boundary, or a suitable state access pattern.
51. Do not pass `BuildContext` into business or data layers. Keep it at
    the presentation/navigation boundary.
52. Do not store `BuildContext` for later use. It is tied to a widget's
    location in the tree and lifecycle.
53. Use `const` widgets whenever their inputs are compile-time
    constants.
54. Give list children stable keys when identity matters, especially for
    reorderable, stateful, or dynamically changing lists.
55. Use `ValueKey` with a stable domain identifier rather than a list
    index when items can move or be inserted/removed.
56. Use `GlobalKey` sparingly. It is not a general-purpose
    state-management or communication mechanism.
57. Avoid unnecessary nesting of `Container`. Prefer focused widgets
    such as `Padding`, `Align`, `DecoratedBox`, `SizedBox`, and
    `ConstrainedBox` when they express the intent more clearly.
58. Avoid hard-coded screen dimensions for responsive layouts. Use
    constraints, `LayoutBuilder`, flexible widgets, and adaptive design.
59. Do not use `MediaQuery` for every layout measurement. Prefer local
    constraints when the decision depends on the available space of a
    component.
60. Use `SafeArea` where content must avoid system intrusions; do not
    add it mechanically to every nested widget.
61. Avoid excessive `IntrinsicHeight` and `IntrinsicWidth`; intrinsic
    measurement can be expensive in complex layouts.
62. Use lazy builders (`ListView.builder`, `SliverList`, etc.) for large
    or unbounded collections.
63. Avoid `shrinkWrap: true` and nested scroll views as default fixes.
    Understand the layout constraints and choose a suitable scroll
    structure.
64. Use `Expanded`, `Flexible`, and constraints intentionally. Do not
    solve layout errors by adding arbitrary fixed heights.
65. Keep visual styling centralized in theme extensions, theme data, and
    design-system components where the project has a shared design
    language.
66. Avoid scattering repeated colors, spacing values, radii, and text
    styles throughout the app.
67. Support text scaling, localization, RTL layouts, and accessibility
    in reusable UI components.
68. Provide semantic labels and meaningful tap targets for interactive
    controls.
69. Do not make a whole large widget rebuild for a tiny independent
    value when a smaller stateful or listening boundary is practical.
70. Use animations purposefully. Dispose animation controllers and avoid
    unnecessary animated rebuilds.

## 5. State management

71. Choose one primary state-management approach for the application or
    feature area and document the conventions. Do not mix approaches
    arbitrarily.
72. Keep UI state, application state, and domain state conceptually
    separate.
73. Keep state as close as possible to where it is used. Lift it only
    when multiple components genuinely need to coordinate.
74. Represent asynchronous UI states explicitly: initial, loading,
    success/data, empty, and failure as appropriate.
75. Avoid multiple booleans that permit contradictory states, such as
    `isLoading`, `hasError`, and `isLoaded` all being true. Prefer a
    sealed state or a single status enum with associated data.
76. Do not put transient presentation details into a global state store
    without a reason.
77. Avoid storing values that can be derived cheaply from existing
    state. Derived state reduces synchronization bugs.
78. Keep state immutable and replace it rather than mutating collections
    in place.
79. Avoid triggering state updates after a component has been disposed.
    Respect the lifecycle of the state-management library and widget.
80. Do not use state management as a substitute for a clear domain or
    repository design.
81. Keep providers/controllers/blocs focused on one feature or cohesive
    use case.
82. Avoid putting navigation, analytics, network transport, and business
    rules all into one state controller.
83. Make loading and error behavior intentional. Decide whether stale
    data remains visible during refresh and how retry works.
84. Avoid unnecessary rebuilds. Select or listen to the smallest state
    slice needed by a widget.
85. Do not create global mutable singletons for application state unless
    their lifecycle and ownership are explicit.

## 6. Architecture and separation of concerns

86. Organize code by feature or domain capability when the application
    is large enough to benefit from it.
87. Keep presentation, domain/business rules, and data access
    responsibilities distinct.
88. The UI should depend on feature-facing abstractions, not directly on
    low-level HTTP clients or database implementations.
89. Repositories should provide a meaningful data contract and hide the
    details of where data comes from.
90. Data sources should handle transport or persistence details; they
    should not own UI decisions.
91. Use use-case/interactor classes when they represent meaningful
    business operations, coordinate multiple dependencies, or clarify a
    complex workflow. Do not create a one-line class for every trivial
    method by default.
92. Avoid circular dependencies between features and layers.
93. Keep shared/core modules small and stable. Do not use `common` as a
    dumping ground.
94. Avoid importing one feature's private implementation from another
    feature. Expose a deliberate public interface.
95. Define dependency direction and enforce it. Inner business rules
    should not depend on Flutter widgets or concrete infrastructure.
96. Use dependency injection at composition boundaries, such as app
    startup or feature setup.
97. Avoid service-locator lookups scattered through business logic.
    Constructor injection makes dependencies visible and tests easier to
    arrange.
98. Keep environment-specific configuration outside business logic. Do
    not hard-code API hosts, secrets, or environment switches in
    widgets.
99. Avoid overengineering. Clean architecture is a tool for managing
    change, not a requirement to maximize folders and interfaces.

## 7. Async, networking, and error handling

100. Always handle errors from `Future` and `Stream` operations
     intentionally.
101. Do not silently swallow exceptions. If an error is intentionally
     ignored, document why.
102. Catch the narrowest meaningful exception type. Avoid broad catches
     that hide programming errors.
103. Convert low-level exceptions into errors meaningful to the layer
     consuming them.
104. Keep user-facing error messages separate from raw exception text.
105. Never expose access tokens, credentials, personal data, or internal
     server details in logs or UI.
106. Check `mounted` before using a `BuildContext` or calling `setState`
     after an asynchronous gap when the widget may have been disposed.
     Prefer lifecycle-safe patterns supported by the Flutter/Dart
     version in use.
107. Do not start network requests from `build()`. Trigger them through
     lifecycle methods, controllers, or explicit user actions.
108. Set timeouts for network operations where appropriate.
109. Handle offline states, retries, cancellation, and duplicate
     submissions intentionally.
110. Do not retry non-idempotent operations blindly. Understand whether
     repeating the request can create duplicate side effects.
111. Keep API serialization and parsing out of widgets.
112. Validate and normalize external input at system boundaries.
113. Treat backend responses as untrusted and potentially incomplete.
     Handle missing, malformed, or unexpected fields safely.
114. Avoid unbounded concurrent requests. Use pagination, debouncing,
     throttling, or cancellation where appropriate.
115. Cancel or invalidate work that is no longer relevant, such as a
     search request superseded by a newer query.
116. Use `async`/`await` for readable asynchronous control flow; avoid
     unnecessary nested callbacks.
117. Do not mark a function `async` if it does not need to be
     asynchronous.
118. Use `unawaited()` only when intentionally starting fire-and-forget
     work, and ensure errors are handled.
119. Avoid using `Future.delayed` as a substitute for understanding
     lifecycle, synchronization, or event ordering.
120. Use streams only when ongoing event delivery is actually needed; do
     not turn one-time results into streams without a reason.

## 8. Performance and resource lifecycle

121. Measure before optimizing. Use Flutter DevTools, performance
     overlays, and profiling builds to identify actual bottlenecks.
122. Use `const` constructors to reduce unnecessary widget recreation
     where possible.
123. Keep rebuild scopes small and avoid expensive work in `build()`.
124. Move expensive computation out of frequently executed build paths.
     Consider isolates for CPU-heavy work when profiling justifies them.
125. Dispose controllers, focus nodes, animation controllers, stream
     subscriptions, and other owned resources.
126. Make ownership clear: the component that creates a disposable
     resource is generally responsible for disposing it, unless
     ownership is explicitly transferred.
127. Avoid retaining large objects, image data, or closures longer than
     necessary.
128. Use image sizing, caching, and decoding strategies appropriate to
     the displayed dimensions.
129. Avoid repeatedly parsing, sorting, or transforming the same large
     collection during rebuilds.
130. Use pagination or incremental loading for large datasets.
131. Avoid unnecessary opacity, clipping, shadows, and layers in highly
     repeated list items; profile before making visual trade-offs.
132. Do not use `RepaintBoundary` everywhere. Add it when profiling
     shows that isolating repaints helps.
133. Keep animations and timers lifecycle-aware; stop them when no
     longer needed.
134. Avoid unnecessary platform-channel calls and repeated disk reads on
     hot UI paths.

## 9. Testing standards

135. Write unit tests for business rules, state transitions, validators,
     formatters, and data transformations.
136. Write widget tests for important UI behavior, accessibility
     semantics, loading/error/empty states, and user interactions.
137. Write integration tests for critical end-to-end user journeys and
     platform-dependent flows where practical.
138. Test behavior, not private implementation details.
139. Use descriptive test names that state the scenario and expected
     outcome.
140. Follow Arrange--Act--Assert or Given--When--Then consistently.
141. Include success, failure, empty, boundary, and invalid-input cases.
142. Test asynchronous behavior deterministically. Avoid arbitrary
     sleeps when a controlled fake, pump, or completion signal is
     available.
143. Mock or fake external boundaries, not every internal class. Prefer
     simple fakes for predictable behavior.
144. Do not make tests depend on execution order, real network
     availability, or shared mutable state.
145. Keep test data readable and use builders/fixtures when they reduce
     repetition.
146. Test important regression scenarios when fixing bugs.
147. Ensure tests assert meaningful outcomes rather than merely checking
     that a method was called.
148. Keep a reasonable test pyramid: many focused unit tests, a useful
     set of widget tests, and fewer high-value integration tests.

## 10. Security, privacy, and data handling

149. Never commit API secrets, private keys, signing credentials, or
     production tokens.
150. Use secure storage for sensitive local credentials; ordinary
     preferences are not a secure vault.
151. Use HTTPS and validate security-sensitive configuration.
152. Do not log tokens, passwords, payment details, or sensitive
     personal information.
153. Request only permissions the feature needs and explain their
     purpose to users.
154. Treat deep links, intent data, clipboard content, and other
     external input as untrusted.
155. Clear sensitive in-memory state when the relevant session ends,
     where appropriate.
156. Follow least privilege for backend access and client capabilities.
     A mobile client is not a trusted enforcement boundary.

## 11. Navigation and user experience

157. Centralize navigation conventions and route definitions when the
     application has multiple flows or deep-link requirements.
158. Keep navigation decisions at the presentation/application boundary,
     not in repositories or low-level data sources.
159. Handle back navigation, deep links, restoration, and authentication
     redirects intentionally.
160. Avoid passing large mutable objects through route arguments. Prefer
     stable identifiers or small immutable arguments.
161. Make loading, empty, error, success, and disabled states visually
     and behaviorally clear.
162. Prevent accidental duplicate submissions for actions such as
     payments or form submission.
163. Preserve user input when recoverable errors occur.
164. Provide meaningful feedback for user actions and avoid blocking the
     whole screen for small local operations.

## 12. Project structure and file organization

165. Prefer feature-first organization for larger applications. A
     typical feature may contain `presentation`, `domain`, and `data`
     folders where those boundaries are useful.
166. Keep each file focused. Split files when they contain multiple
     unrelated types or become difficult to navigate---not based on an
     arbitrary line limit.
167. Avoid giant barrel files that re-export an entire application and
     hide dependency relationships.
168. Keep public exports deliberate. Do not expose implementation
     details unnecessarily.
169. Put app-wide theme, routing, localization, and dependency
     composition in clearly owned locations.
170. Keep generated files generated. Do not manually edit code that is
     regenerated by build tools.
171. Keep assets organized by feature or purpose and reference them
     through a consistent mechanism.
172. Avoid folders named `misc`, `temp`, or `stuff`; choose names that
     describe ownership and purpose.

## 13. Packages, tooling, and code quality gates

173. Prefer Flutter SDK and Dart standard-library capabilities before
     adding a dependency.
174. Add a package only when its maintenance status, license,
     compatibility, security, and value have been evaluated.
175. Avoid multiple packages that solve the same problem without a clear
     reason.
176. Pin or constrain dependencies thoughtfully and review changes
     during upgrades.
177. Use `flutter analyze` and `dart format` as routine checks.
178. Configure `analysis_options.yaml` to enforce agreed team standards.
179. Treat analyzer suppressions as exceptions. Keep them narrow and
     explain why they are needed.
180. Run relevant tests before merging.
181. Use CI to run formatting checks, static analysis, tests, and build
     validation.
182. Keep Flutter/Dart SDK constraints and tool versions documented for
     the team.
183. Review dependency and SDK upgrades for breaking changes rather than
     applying them blindly.

## 14. Pull request and refactoring standards

184. Make refactoring changes in small, reviewable steps.
185. Preserve existing behavior unless the task explicitly changes
     behavior.
186. Separate behavior changes from mechanical refactoring where
     possible.
187. Establish a baseline with tests and analyzer output before large
     refactors.
188. Do not rename, move, or rewrite unrelated code just because you are
     touching a file.
189. Remove abstractions that add indirection without improving clarity,
     testability, or change isolation.
190. Avoid introducing a new architecture or state-management library as
     part of an unrelated cleanup.
191. Explain non-obvious trade-offs in the pull request description.
192. Review the diff for accidental API changes, logging, debug code,
     unused dependencies, and generated-file noise.
193. Prefer incremental migration over a risky application-wide rewrite.
194. Verify behavior on relevant screen sizes and platforms when UI or
     platform code changes.

------------------------------------------------------------------------

## 15. Common anti-patterns to flag during code review

Flag these for review; determine whether they are genuinely harmful in
context:

-   A huge `build()` method containing unrelated UI sections and
    business decisions.
-   Complex widget-returning helper functions used as a substitute for
    component boundaries.
-   Network calls, database access, or state mutation inside `build()`.
-   Business logic inside widgets, UI components, or low-level API
    clients.
-   A single controller/BLoC/provider responsible for an entire
    application.
-   Multiple booleans representing mutually exclusive states.
-   Mutable global variables or undocumented singleton state.
-   `BuildContext` passed into repositories or domain services.
-   `setState` used for state that must be shared across distant
    features.
-   A service locator called from every class instead of explicit
    dependency injection.
-   `dynamic`, `!`, and `late` used to bypass type or lifecycle design.
-   Catch-all exception handlers that discard errors.
-   Arbitrary delays used to hide race conditions.
-   `GlobalKey` used for ordinary parent-child communication.
-   `shrinkWrap: true` used to silence layout problems without
    understanding them.
-   Excessive nesting, deeply chained ternaries, or one-letter
    identifiers.
-   Repeated design values scattered across the UI.
-   Abstractions with only one trivial implementation and no real
    boundary or testing value.
-   Tests coupled to private methods or implementation structure.
-   Unbounded lists, requests, streams, subscriptions, or timers.
-   Unnecessary package dependencies or duplicated functionality.

## 16. Suggested feature structure

Use this as a starting point, not a mandatory folder template for every
feature:

``` text
lib/
  app/
    app.dart
    router/
    di/
    theme/
  core/
    network/
    errors/
    logging/
    common/
  features/
    authentication/
      data/
        datasources/
        models/
        repositories/
      domain/
        entities/
        repositories/
        usecases/
      presentation/
        pages/
        widgets/
        state/
    profile/
      data/
      domain/
      presentation/
```

For a small feature, fewer folders may be clearer. Add layers when they
represent meaningful boundaries rather than creating empty structure.

## 17. Example: prefer a widget class for meaningful UI

### Avoid when the helper grows complex

``` dart
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildProfileHeader(context),
          _buildProfileDetails(context),
          _buildProfileActions(context),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    // More UI, conditionals, and layout logic...
    return const Placeholder();
  }

  Widget _buildProfileDetails(BuildContext context) {
    return const Placeholder();
  }

  Widget _buildProfileActions(BuildContext context) {
    return const Placeholder();
  }
}
```

### Prefer focused widgets when the sections are meaningful components

``` dart
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
        children: [
          ProfileHeader(),
          ProfileDetails(),
          ProfileActions(),
        ],
      ),
    );
  }
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
```

A tiny one-off helper is still acceptable when it improves local
readability. The goal is a clear component boundary, not banning a
particular syntax.

## 18. Example: model asynchronous state explicitly

Instead of maintaining several booleans that can contradict one another:

``` dart
bool isLoading = false;
bool hasError = false;
User? user;
```

Prefer a state model that makes the possible states explicit. For
example, with Dart 3 sealed classes:

``` dart
sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.user);

  final User user;
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);

  final String message;
}
```

Use the state-management framework's idiomatic equivalent if it already
provides a suitable state model.

## 19. Cursor AI refactoring instructions

Copy the following prompt into Cursor project rules or use it when
asking Cursor to refactor a feature.

``` text
Act as a senior Flutter/Dart engineer reviewing and refactoring a production application.

Follow the project's existing architecture, dependencies, naming conventions,
and state-management approach unless there is a concrete reason to change them.

Apply these standards:

1. Preserve existing behavior and public contracts unless the task explicitly
   requests a behavior change.
2. Prefer readable, simple, maintainable, strongly typed Dart.
3. Use immutable models and final fields where appropriate.
4. Keep widgets focused. Extract substantial or reusable UI into dedicated
   widget classes. Do not mechanically ban all functions that return Widget;
   use judgment based on complexity, reuse, and testability.
5. Keep build methods declarative and free of side effects, I/O, and business logic.
6. Separate presentation, business rules, and data access.
7. Keep dependencies explicit and use the project's existing dependency
   injection approach.
8. Represent asynchronous states clearly and handle errors intentionally.
9. Avoid unnecessary rebuilds, abstractions, packages, and architecture layers.
10. Respect Flutter widget lifecycles and dispose resources that the code owns.
11. Use stable keys for dynamic lists when item identity matters.
12. Add or update tests for changed business behavior and important UI behavior.
13. Follow `dart format` at 80 columns and resolve relevant flutter analyze warnings.
14. Do not make unrelated changes or rewrite files merely for stylistic preference.
15. Do not invent APIs or assume package behavior. Inspect the project's
    dependencies and existing usage before making changes.

Before editing:
- Inspect the relevant feature and its neighboring code.
- Identify the current architecture and state-management conventions.
- Identify behavior that must remain unchanged.
- Explain the proposed refactoring briefly.

While editing:
- Make focused, incremental changes.
- Prefer the smallest change that produces a meaningful improvement.
- Reuse existing project abstractions where appropriate.
- Do not add a dependency without explaining why it is needed.

After editing:
- Summarize the files changed and why.
- Report tests and static analysis that were run.
- Identify any remaining risks or work that could not be verified.
- Do not claim tests passed unless they were actually executed.
```

------------------------------------------------------------------------

## 20. Recommended minimum quality checklist

Use this checklist before considering a refactored feature complete.

-   [ ] Responsibilities are clear and separated.
-   [ ] Widgets are focused and `build()` methods have no side effects.
-   [ ] Business logic is not coupled to Flutter UI.
-   [ ] State is immutable and impossible/conflicting states are
    minimized.
-   [ ] Async operations and errors are handled intentionally.
-   [ ] Controllers, subscriptions, and other owned resources are
    disposed.
-   [ ] Dependencies are explicit and abstractions have a clear purpose.
-   [ ] Dynamic lists use appropriate keys.
-   [ ] UI handles loading, empty, success, and failure states.
-   [ ] Layout supports relevant screen sizes, text scaling, and
    accessibility.
-   [ ] Tests cover important behavior and regression cases.
-   [ ] `dart format` has been applied at 80 columns.
-   [ ] `flutter analyze` has no unexplained issues.
-   [ ] No secrets, debug code, dead code, or accidental unrelated
    changes remain.

------------------------------------------------------------------------

## Final principle

**Senior-level Flutter code is not code with the most abstractions, the
most layers, or the fewest lines. It is code where responsibilities are
clear, behavior is predictable, dependencies are understandable, tests
are practical, and future changes are safe.**

Use these standards as a review framework---not as a reason to
overengineer straightforward features.
