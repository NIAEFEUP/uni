# Maintaining Uni diagnostics

## Measure an operation

Use the single entry point in `lib/observability/telemetry.dart`. The user-facing action owns its counter. For example, both login methods go through `SessionNotifier.login`, which measures `Operation.signIn`. Within that action the federated flow measures the SIGARRA token exchange separately.

```dart
final response = await Telemetry.measure(
  Operation.oidcExchange,
  () => endpoint.call(),
  classifyResult: (response) =>
      response.success ? Outcome.success : Outcome.upstream,
);
```

Add an enum member with a fixed title when introducing an operation. Throwing actions keep their normal exception behavior. Classify expected failures from typed exceptions or bounded results. Each completed action emits one counter and one duration in milliseconds. Dimensions are operation, outcome, platform and release. A sampled span carries those dimensions and trace linkage. Errors retain filtered Uni source locations. Never pass a request, URI, username, response body or exception message as a dimension.

The SDK groups errors, samples spans and batches metrics in memory. Uni supplies an in-memory HTTP transport to check the persisted consent grant at dispatch, abort locally on withdrawal, and require an HTTP acknowledgement for a manual report. Flutter sessions use the same guarded transport. Native capture is disabled. Neither a native process death nor a lost network send can reliably appear in the Flutter session counts.

Run `flutter test test/unit/privacy/privacy_test.dart` in the app package. The synthetic SDK test inspects serialized HTTP bodies and verifies one parent and child span on the same trace. The migration test runs on a clean mobile install with `flutter test integration_test/privacy_storage_test.dart -d DEVICE`.

## Sentry dashboard and alert acceptance

Filter every panel by project and environment. Label the dashboard **Opted-in Uni attempts**. Split by release and platform. Sum the counter values of `uni.operation.attempt`. Show the numerator and total beside each percentage.

| Panel | Numerator | Total |
| --- | --- | --- |
| Sign-in service error rate | signIn with outcome defect or upstream | All signIn |
| Wrong credentials, cancellations and offline attempts | signIn with the corresponding outcome, one series each | All signIn |
| Schedule refresh | scheduleRefresh with success (fresh), cached or unavailable, one series each | All scheduleRefresh |
| Timing | p50 and p95 of uni.operation.duration, by operation and outcome | Show attempt count alongside |

Use oidcDiscovery, oidcCallback, oidcExchange and sigarraLogin for drill-down only. From an affected release and time range, filter spans by operation and outcome, open a sampled trace and inspect the failing step and grouped error. Compare adjacent releases on the same platform. Metrics are collected independently of the 2% trace sample.

Proposed initial alert thresholds for maintainer approval are at least 50 sign-ins and over 10% service errors in 30 minutes, or at least 50 schedule refreshes and over 10% unavailable. Configure a separate uptime monitor for the public [SIGARRA FEUP page](https://sigarra.up.pt/feup/pt/web_page.inicial). Record the named responder, destination, observed delivery and recovery in the release PR. A public page check measures availability independently of the app and authenticated endpoints.

## Handling data and requests

| Data | Purpose and access | Retention and removal |
| --- | --- | --- |
| Credentials, tokens, cookies | Device secure storage for remembered sessions. Uni contacts university services to sign in and fetch academic records. | Removed on logout or local reset. University record corrections go to the university. |
| Academic cache, photos, downloads | Device-local offline access. ObjectBox stores authenticated ciphertext per category. Only category names and internal IDs are indexed. Download names and contents are encrypted. | Reset removes stores and keys. Download cleanup checks every 14 days for files older than 30 days. External viewers receive a temporary readable file. Uni removes viewer copies at startup and after use. |
| Preferences, reminders | Device settings, cached timestamps, locally displayed notifications. OS notification surfaces can display reminders. | Local reset clears preferences and cancels Uni notifications. A reset marker allows cleanup to resume at startup. |
| Map tiles, news images, browser sign-in | Map and media providers receive ordinary HTTP requests. Browser sign-in and external viewer apps operate under their own storage policies. | Uni clears its local media cache on reset. An exported JSON file is readable and managed where the student saved it. |
| Optional automatic diagnostics | Sentry ingestion and authorized project members. Fixed outcomes, timings, sampled traces, filtered source frames and release sessions. | Withdrawal stops new automatic sends. NIFEUP must confirm and publish project retention, access, processing terms and transfers for the release. |
| Student-submitted feedback | NIFEUP maintainers review the message, optional email, re-encoded images and optional diagnostic notes in Sentry. | Requests go to the published privacy mailbox with the report reference. Confirm historical report ownership and retention after the legal transition. |

For a report request, use the reference as the event ID in the correct Sentry project. Verify the requester's authority before disclosing report contents. Check the feedback event and every attachment. For an approved deletion, remove the report and its attachments using project administration, verify each lookup fails, and reply through the privacy mailbox. Keep the minimum request-handling record required by the team's approved policy. Exercise the procedure with a synthetic report and image before release.

Release maintainers supply the four UNI policy variables used by the release workflow and verify both languages, actual links, contact delivery and Terms acceptance. Sentry administrators must verify server-side payloads, access, retention, agreements, historical reports and alert routing in the test project. Mobile maintainers must verify fresh installs, upgrades, withdrawal, background sends and crash behavior on each supported OS. Record the observed results and owner in the draft PR.
