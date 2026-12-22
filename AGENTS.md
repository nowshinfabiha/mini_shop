# Agent guide: mini_shop

Flutter home task (Mini Shop App). Package: `com.example.mini_shop`.

**Before changing anything, read these in full:**

1. **[CLAUDE.md](CLAUDE.md)**: requirements, data source, architecture, git workflow. It applies to every coding agent, not only Claude Code.
2. **[DESIGN.md](DESIGN.md)**: UI, theme and screens.
3. **[SETUP.md](SETUP.md)**: run steps, README and submission.

## Rules that are easy to break

The scaffold was generated with Firebase, auth and dotenv. **The assignment does not use them. Remove them; do not extend them.**

- The only data source is the DummyJSON API (`https://dummyjson.com`), with no API key or backend.
- `flutter pub get` and `flutter run` must work with no extra setup.
- Riverpod only, with manual providers. Routes only in `lib/src/routing/app_router.dart`.
- Keep UI, state and data in separate layers. Widgets never call Dio or `shared_preferences`.
- Commit after each milestone, never everything in one commit.
- `flutter analyze` must show no errors.
- Keep the code simple: the developer must explain and change it in an interview.