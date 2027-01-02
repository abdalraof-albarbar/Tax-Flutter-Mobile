# Development rules

- Use only server-provided database records for application data. Never invent values, infer names from IDs, or substitute local fallback data. Report missing fields or records to the user and show a clear unavailable state. Never submit sample data to the server.

- Layers: `lib/view`, `lib/controllers`, `lib/services`, `lib/models`. Views never call HTTP or storage.
- Keep code simple and readable; no extra abstractions. Files under 300 lines.
- Arabic-first RTL UI.
- No default server URL, no hidden errors, no silent fallbacks.
- Do not invent APIs: only call routes that exist in Tax-backend `routes/flutter.php`.
- New work goes on a new branch with a pull request; never push to `main` directly.
- Before a PR: `dart format lib test`, `flutter analyze`, `flutter test`.
- Never commit secrets, tokens or passwords. The repository is public.
