# HikeCrew

HikeCrew is a Flutter app for finding public group hikes and going with a crew. You can browse and search hikes, filter them by difficulty, save the ones you like, and open a hike to see the stats, where to meet, the plan for the day and the weather forecast. You can also join hikes, host your own and share a gear checklist with everyone going. Everything is saved on the phone, and each account sees its own hikes.

This is my final project for my mobile app class, built over 4 weeks. Each week has its own section below so you can see what got added when. In the code, comments that start with `week 2:` or `week 3:` mark the parts added in those weeks, and anything without a week tag is from week 1.

## Week 1: the core app

- Login screen (no real accounts yet, log in or sign up just takes you in)
- Home with a bottom nav for All hikes, My hikes and Profile
- All hikes list with search, difficulty filters and a bookmark on each hike
- Hike details with the stats, meeting spot and the plan
- Difficulty is worked out from miles and elevation gain
  - Easy: under 3 miles and under 400 ft
  - Hard: 8+ miles or 1500+ ft
  - Moderate: everything else

## Week 2: joining, gear, hosting and profile

Everything below stays in sync across screens while the app is running. Nothing is saved to disk yet, the state lives in the providers.

- Join hike works and flips to Leave hike, and the going count updates right away. If you're the host you see You are hosting instead
- Details and Gear are a real tab bar on the hike details screen
- Gear tab with a packed count, a progress bar and a shared checklist
  - Claim an unclaimed item and it's yours
  - Only the person who claimed an item can check it off
  - Add a shared item from a small popup (empty names aren't allowed)
- Create hike form, opened from the plus button on All hikes or My hikes
  - Title, meeting spot, date, time, miles, elevation gain and cell service
  - The difficulty pill updates live as you type, using the same rule as above
  - Checks every field before publishing and shows the problem under the box
  - Publishing makes you the host and the first person going, then jumps to My hikes
- My hikes with an Upcoming and Past hikes toggle, the hikes you're going on (with your gear line) and the hikes you're hosting
- Profile with your name and bio, Edit profile, hikes joined and hosted counts, settings rows and Log out
- Sample hike dates are worked out from today, so they always show as upcoming
- The current user's name lives in `lib/data/current_user.dart` (replaced by real accounts in week 3)

## Week 3: saved data, real accounts, search and weather

The app doesn't forget anything anymore. Close it, reopen it, and everything is still there.

- **Local database** with sqflite (`lib/data/`)
  - Tables for users, hikes, hike participants, gear items and bookmarks, with foreign keys
  - All the table setup lives in `migrations.dart`, one list of SQL per version, so the layout can change later without wiping anyone's data
  - The sample hikes and crew are only added the first time the database is made, with dates worked out from today
  - `HikeRepository` is now an abstract class. `SqliteHikeRepository` saves to the phone and `InMemoryHikeRepository` is used by the tests
  - Joining, leaving, claiming, packing, adding gear, publishing and bookmarking all save right away
  - A spinner shows on first load, and if the database fails you get a friendly message with a Try again button
- **Real accounts**
  - Sign up with name, email, password and confirm password. Checks the email format, a password of at least 8 characters and that both passwords match
  - Duplicate emails are turned away with a clear message
  - Passwords are stored as a salted SHA-256 hash with a random salt per account, never as plain text. Accounts only live on this device, there's no server
  - Log in shows an inline error for a wrong email or password
  - You stay signed in after closing the app (the signed in user id is saved with shared_preferences). Log out clears it and goes back to Login
  - `AuthProvider` replaced the hardcoded current user. Joins, hosted hikes, gear claims and bookmarks belong to whoever is signed in, so two accounts on one phone each see their own My hikes
  - Edit profile saves to the database
- **Search and Saved**
  - The search bar matches title, trail name, location and meeting spot, ignores caps, and works together with the difficulty chips
  - A Saved chip at the end of the chips shows only your bookmarked hikes
  - Friendly empty message when nothing matches
- **Weather card** on Hike details, using the free Open-Meteo API (no key needed)
  - Hikes now have a latitude and longitude. The sample hikes have rough coordinates, and new hikes look up their town with the Open-Meteo geocoding API when you publish. If the lookup fails the hike still publishes, just without weather
  - The create hike form now has separate Meeting spot and Town or area boxes, so the town can be looked up
  - Shows the high in °F, a short condition like Mostly sunny, the hike day line (high, low, rain chance, wind in mph) and a status pill
  - **GO · Conditions look good** when rain chance is under 40%, wind is under 25 mph and the high is between 40 and 95 °F. Otherwise **CHECK** with the main reason
  - Open-Meteo only forecasts about 16 days ahead, so later hikes say "Forecast available closer to the hike"
  - Small spinner while loading, and "Could not load the forecast" with Try again if it fails
  - The networking is in `WeatherService` and the parsing and GO rule are in `lib/models/forecast.dart`, so they're tested without internet
- **Tests** for password hashing and the sign up rules, the difficulty rule, the search filter, weather parsing and the GO rule, plus the provider tests from week 2 updated for accounts

## How to run it

You need Flutter installed and an Android emulator or iOS simulator running.

```
flutter pub get
flutter run
```

To run the tests:

```
flutter test
```

The app downloads the Inter font the first time it opens and the weather card needs internet, so the emulator needs to be online. The database is made the first time the app opens. To start fresh, uninstall the app from the emulator.

## Project layout

```
lib/
  main.dart        starts the app
  theme/           colors, fonts and widget styles
  models/          Hike, GearItem, AppUser, the forecast, search and sign up rules
  data/            the database, repositories, saved session, password hashing and weather service
  providers/       app state with Provider
  screens/         full screens
  widgets/         reusable pieces like the hike card
```

## Packages

- provider for state
- google_fonts for Inter
- intl for formatting dates and times
- sqflite and path for the local database
- shared_preferences to remember who's signed in
- crypto for the salted SHA-256 password hashes
- http to call the Open-Meteo forecast and geocoding APIs
