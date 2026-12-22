<img src="./assets/icon.png" width="80" height="80" alt="" />

# MobiLaunch

A Flutter starter kit for apps with accounts, subscriptions and AI. Firebase handles sign-in, RevenueCat handles payments, and the chat works with Gemini or OpenAI. There are four example apps to build on.

I'm Herman Palmgren ([X](https://x.com/palmgren_herman), [YouTube](https://www.youtube.com/@HermanPalmgren)), and I build products in Stockholm. I used to sell MobiLaunch. Now it is open source and free.

## Get started

You need [Flutter](https://docs.flutter.dev/install) 3.47 or later, but not 3.50.0, which leaves `.env` out of Android apps.

```bash
git clone https://github.com/mobi-launch/mobilaunch_flutter.git
cd mobilaunch_flutter
cp .env.example .env
flutter pub get
flutter run
```

The app runs before you connect anything. The start screen shows what is connected, and opens every screen and example app.

When you want accounts, payments or AI, follow the docs at [mobilaunch.io](https://www.mobilaunch.io/docs).

## Find your way around

| Folder | What is in it |
| --- | --- |
| `lib/main.dart` | Starts the app and picks the first screen |
| `lib/config` | The name, links, colors and fonts |
| `lib/features` | The screens, one folder for each feature |
| `lib/providers` | What the screens read and call |
| `lib/services` | The calls to Firebase, RevenueCat and the AI |
| `lib/data` | Users, and how they are stored |
| `lib/example_apps` | Four small apps. Delete them when you don't need them, together with the `camera` and `flutter_markdown_plus` packages |
| `functions` | The Cloud Function that keeps your OpenAI key |
| `test` | Tests that run without any accounts |

Before you send a change, run the same checks as GitHub Actions:

```bash
dart format lib test
flutter analyze
flutter test
```

## License

[MIT](./LICENSE)

The fonts, [Familjen Grotesk](./assets/fonts/familjen_grotesk/OFL.txt) and [Inter](./assets/fonts/inter/OFL.txt), have the SIL Open Font License. The Google logo on the sign-in button belongs to Google, and you may only use it for [signing in with Google](https://developers.google.com/identity/branding-guidelines).
