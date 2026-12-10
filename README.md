# Movies

Movies is a Flutter app for discovering films, checking their ratings and trailers, and keeping a personal watchlist. I built it during my Flutter development training at Route Academy.

## Features

- Browse recent movies and filter the catalog by genre.
- Search for films and view posters, ratings, runtimes, summaries, and genres.
- View screenshots, cast information, related films, and YouTube trailers when the catalog provides them.
- Create an account, sign in with email or Google, and request a password reset by email.
- Save movies to a watchlist, revisit recently opened titles, and update your name, phone number, and avatar.

## Screenshots

Captured on an Infinix X604 running Android 10.

| Home | Search | Browse by genre |
| :---: | :---: | :---: |
| <img src="screenshots/home.png" alt="Home with the featured carousel and Action collection" width="210"> | <img src="screenshots/search-results.png" alt="Movie search results for Doctor Strange" width="210"> | <img src="screenshots/browse-animation.png" alt="Browsing movies in the Animation genre" width="210"> |

| Movie details | Onboarding | Sign in |
| :---: | :---: | :---: |
| <img src="screenshots/movie-details.png" alt="Movie details with a trailer action, runtime, and rating" width="210"> | <img src="screenshots/onboarding-welcome.png" alt="Welcome screen with the Explore Now action" width="210"> | <img src="screenshots/login.png" alt="Sign-in screen with email and Google options" width="210"> |

## Technologies

| Tool | Used for |
| --- | --- |
| Flutter and Dart | Android UI, navigation, forms, and responsive layouts |
| BLoC and Cubit with `flutter_bloc` | Catalog, search, movie details, authentication, watchlist, and history state |
| Dio and the YTS-compatible movie API | Catalog, search, and movie metadata |
| Firebase Authentication and Google Sign-In | Account and session management |
| Cloud Firestore | Account profiles, watchlists, and movie history |
| `flutter_svg` and `url_launcher` | SVG assets and opening trailers in an external app |

## Project Structure

- `lib/features/` groups onboarding, authentication, home, search, browse, movie details, and profile. Feature folders keep data sources and repositories close to the screens and state that use them.
- `lib/core/` holds the API client, theme, shared UI state, and asset names.
- `lib/shared/widgets/` contains reusable form fields, buttons, navigation icons, and poster cards.
- `assets/` contains the onboarding artwork, icons, and avatars.

## What I Learned

- Building a multi-screen Flutter app with named routes, tab navigation, and form validation.
- Using Cubit for authentication and BLoC events for asynchronous catalog and account data.
- Parsing API responses and showing loading, empty, and retry states.
- Storing account data in Firestore under each signed-in user’s Firebase UID.
- Reusing UI components and adjusting layouts for actual Android screen sizes and system insets.

## Getting Started

Use Flutter with Dart 3.12.2 or newer in the 3.x series, the Android SDK, JDK 17 or newer, and an Android device with USB debugging enabled.

```sh
git clone --branch main https://github.com/hegazy-dev/movies-app.git
cd movies-app
flutter pub get
flutter devices
```

1. Register `com.example.movies` as an Android app in your Firebase project. Put its downloaded `google-services.json` in `android/app/`.
2. In Firebase Authentication, enable Email/Password and Google. Add the SHA fingerprints for your Android signing certificate, then download the updated Android configuration. The Google Sign-In plugin reads the web OAuth client ID from this file. [Firebase Android setup](https://firebase.google.com/docs/android/setup) · [Google Sign-In setup](https://firebase.google.com/docs/auth/android/google-signin)
3. Create a Firestore database and apply the owner-only rules in [firestore.rules](firestore.rules) to that project. The app stores each user’s profile and movie lists under `users/{uid}`. [Firestore setup](https://firebase.google.com/docs/firestore/quickstart?platform=flutter)
4. Run `flutter run -d <android-device-id>`. If your Firebase setup requires a separate web OAuth client ID, pass it with `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>`.

The movie catalog uses the configured public endpoint without an API key. A network connection is required for Firebase and live movie data.

## Author

**Mahmoud Hegazy**

- [GitHub](https://github.com/hegazy-dev)
- [LinkedIn](https://linkedin.com/in/mahmoud-hegazyy)

## Acknowledgments

Thanks to Route Academy for the Flutter development training and to the movie catalog provider for the film metadata and poster images.
