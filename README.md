# HikeCrew

HikeCrew is a Flutter app for finding public group hikes and going with a crew. Anyone with the app can post a hike, and everyone else sees it right away. You can search and filter hikes, save the ones you like, sort them by how close they are, join a hike, split the gear with a shared checklist, chat with the crew, check the weather and any real weather alerts for the trailhead, and open the meeting spot in your maps app. Hosts can edit or cancel their hikes.

It runs on Firebase, so people on different phones see the same hikes, the same crew, the same checklist and the same chat, live.

This is my final project for my mobile app class, built over 4 weeks. Each week has its own section below so you can see what got added when. In the code, comments that start with `week 2:`, `week 3:` or `week 4:` mark the parts added in those weeks, and anything without a week tag is from week 1.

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

In week 4 the local database and on-phone accounts were replaced by Firebase, and the town lookup was replaced by Google Places. This section shows what week 3 was.

The app doesn't forget anything anymore. Close it, reopen it, and everything is still there.

- **Local database** with sqflite (`lib/data/`)
  - Tables for users, hikes, hike participants, gear items and bookmarks, with foreign keys
  - All the table setup lives in `migrations.dart`, one list of SQL per version, so the layout can change later without wiping anyone's data
  - The sample hikes and crew are only added the first time the database is made, with dates worked out from today
  - `HikeRepository` is now an abstract class. `SqliteHikeRepository` saves to the phone and `InMemoryHikeRepository` is used by the tests
  - Joining, leaving, claiming, packing, adding gear, publishing and bookmarking all save right away
  - A spinner shows on first load, and if the database fails you get a friendly message with a Try again button
- **Real accounts**
  - Sign up with your name and email, and the email format is checked
  - Duplicate emails are turned away with a clear message
  - Accounts only live on this device in the users table, there's no server
  - Log in with just your email. If there's no account for it you get an inline message. There are no passwords, this week only needed a working database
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
- **Tests** for the sign up rules, the difficulty rule, the search filter, weather parsing and the GO rule, plus the provider tests from week 2 updated for accounts

## Week 4: Firebase, Google Places, weather alerts and the crew

The app went from one phone to everyone.

- **Firebase Auth** for accounts
  - Sign up with your name, email and a password (6+ characters). It makes a Firebase account and a `users` document
  - Log in, log out, and you stay signed in between launches
  - Firebase errors show as plain words, like "Wrong email or password" or "That email is already in use"
  - Forgot password really emails a reset link
  - Edit profile saves your users document and updates your name on every hike you're in
- **Cloud Firestore** for everything else, all live
  - Hikes, crews, gear, chat and bookmarks update on every phone within a second or two, no refreshing
  - Joining and leaving only add or remove your own spot, so two people joining at once can't undo each other
  - Claiming gear runs in a Firestore transaction, so two people can't claim the same item
  - The app starts empty. All hikes and My hikes have friendly empty states that point you to Create hike
  - Spinners while loading, and a Try again message if something can't load. Firestore's offline copy stays on
  - Security rules in `firestore.rules` (below)
- **Google Places** for the trail and the meeting spot
  - There's no separate title anymore. You pick the trail or peak (like Mt Rubidoux) and that's the hike's name
  - Both boxes on Create hike and Manage hike search as you type (about 300 ms after you stop) and show matches under the box
  - Picking a trail looks up the 3 closest parking lots with a Places nearby search, makes the nearest one the meeting spot, and shows the others as chips you can tap
  - Then it fills in the miles and climb for you: walking directions from the meeting spot to the trail come from OpenStreetMap's free routing server, the heights along the way come from Open-Meteo, and the app doubles the walk for a round trip and adds up the climbs. The height data is coarse, so it's smoothed and wiggles under 10 m are ignored. For Mt Rubidoux it gives 2.8 mi and 486 ft. A note under the boxes says the numbers were filled in, and the host can change them
  - One session token covers the typing and the pick, so Google bills it as one search
  - Picking a place gets only its id, name, address and coordinates, which keeps it in the cheapest tier
  - If Places is down or there's no key, you can still type a plain spot. The form says weather and maps won't be available for it
  - View meeting spot opens the phone's maps app at the place
  - Hike photos are real Google Places photos of the trail (or of the meeting spot for hikes saved before trails had ids), with the photographer's name on the photo like Google asks. Photo links expire, so only the place id is saved and the photo is looked up once each time the app opens. With no key or no photo, the stock photos show instead
- **Weather from two APIs**
  - Open-Meteo still gives the forecast numbers
  - The US National Weather Service (api.weather.gov) gives real active alerts for the trailhead, shown with the event and severity. Tap one to read the headline
  - If Open-Meteo fails, the NWS hourly forecast for the hike's start time is used instead
  - Status pill: **ALERT** plus the event if there's an active alert, **CHECK** plus the main reason if conditions are rough, **GO · No weather alerts** if conditions are good and NWS answered
  - Good conditions mean rain chance under 40%, wind under 25 mph and a temperature from 40 to 95 °F
  - Outside the US, or if NWS doesn't answer, the card shows the conditions with a note that alert data isn't available. It never says "no alerts" unless NWS actually checked
- **Host tools**
  - Manage hike reuses the Create hike form, filled in, with the same checks, place search and live difficulty card
  - Cancel hike, after a confirm popup. Cancelled hikes leave All hikes and My hikes, and anyone who opens one sees a Cancelled label
  - The host can remove any gear item. Everyone else can remove items they added that nobody has claimed yet
- **People**
  - Who's going on Hike details, by name, with the host marked
  - A Chat tab next to Details and Gear. The crew can read and send messages live, newest at the bottom, with names and times, and delete their own. The host can delete any message. People who haven't joined see "Join the hike to chat". The newest 100 messages load
  - Unclaim gear you haven't packed yet
- **Phone features**
  - Share on Hike details sends a plain text summary (title, date and time, place, address, distance and gain)
  - A Near me chip on All hikes asks for location the first time, then sorts hikes closest first and shows "12.4 mi away" on each card. If location is off or blocked you get a clear message with a Settings button. Hikes without coordinates go to the end
- **Polish**
  - New app icon and launch screen, a mountain mark in the theme colors
  - Privacy and Help on the Profile open short popups. The Notifications row came out since there's nothing to set yet
  - Every icon button has a screen reader label, decorative photos are skipped by screen readers, and text wraps instead of overflowing with large system text
  - The sample hikes, sqflite, path, shared_preferences and the Open-Meteo town lookup are gone

## How it works

Screens never call Firebase or the web APIs directly. Each screen reads a **provider**, the provider calls a **repository or service**, and the raw JSON is read by small **model** classes that have no Flutter or network code in them, so they're easy to test.

```
screens and widgets  ->  providers  ->  repositories and services  ->  Firebase / Places / Open-Meteo / NWS
                                     \->  models (parsing and rules)
```

- `HikeRepository` is an abstract class. `FirestoreHikeRepository` is the real one and `InMemoryHikeRepository` is a fake the tests use
- Providers listen to Firestore streams with `snapshots()`, keep the latest list, and call `notifyListeners()` so the screens redraw

## Firebase data model

```
users/{uid}
  displayName, bio, createdAt

users/{uid}/saved/{hikeId}
  savedAt                       (one doc per bookmark, the id is the hike id)

hikes/{hikeId}
  hostId, hostName, title, trailName,
  location                      (what was typed in the meeting spot box)
  placeId, placeName, formattedAddress, latitude, longitude   (from Google Places, empty for a typed spot)
  trailPlaceId                  (the picked trail's Google place id, used for its photo)
  dateTime, miles, elevationGainFeet, cellService, planText,
  status                        ("active" or "cancelled")
  participantIds                (list of uids, the host is first)
  participantNames              (map of uid to name)
  createdAt

hikes/{hikeId}/gear/{gearId}
  name, addedById, claimedById, claimedByName, packed, createdAt

hikes/{hikeId}/messages/{messageId}
  authorId, authorName, text, createdAt
```

Difficulty isn't stored. It's worked out from miles and elevation gain every time.

No composite indexes are needed. The hikes list is filtered and sorted on the phone, and the gear and chat queries only order by one field, which Firestore indexes on its own.

### Security rules

`firestore.rules` is in the repo root:

- Anyone signed in can read hikes, gear, messages and profiles
- You can only create or edit your own profile, and only you can see or change your bookmarks
- A new hike has to list you as the host and the only person going
- Only the host can edit or cancel a hike, and the host can't change who's going
- Anyone can join or leave, but only by adding or removing their own uid and name. Nobody can join a cancelled hike, and the host can't leave
- Gear: the crew can add unclaimed items. You can claim an unclaimed item or unclaim your own, only the person bringing an item can check it off, and only the host or the person who added an unclaimed item can delete it
- Chat: the crew can post as themselves, and the author or the host can delete. Messages can't be edited

## Setup

You need Flutter, an Android emulator or phone, and Node.js for the Firebase CLI.

### 1. Firebase

1. Create a project at [console.firebase.google.com](https://console.firebase.google.com)
2. Authentication, then Sign-in method, then turn on **Email/Password**
3. Firestore Database, then Create database, in production mode
4. Install the tools and connect the app:

```
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android
```

That writes `lib/firebase_options.dart`, `android/app/google-services.json` and `firebase.json`. These are fine to commit, they only identify the project.

5. Deploy the security rules:

```
firebase deploy --only firestore:rules
```

### 2. Google Places key

1. In [console.cloud.google.com](https://console.cloud.google.com), pick the same project and link a billing account (Places needs one, the free monthly amount covers a class project)
2. APIs & Services, then Library, then enable **Places API (New)**
3. APIs & Services, then Credentials, then Create credentials, then API key
4. Edit the key and under API restrictions pick **Places API (New)** only
5. Copy `env.example.json` to `env.json` in the project root and paste the key in:

```json
{
  "PLACES_API_KEY": "your-key-here"
}
```

`env.json` is in `.gitignore`, so the key never goes in the repo. The app reads it when it's built, not from a file on the phone.

Open-Meteo, the National Weather Service and the OpenStreetMap routing server don't need keys.

## How to run it

```
flutter pub get
flutter run --dart-define-from-file=env.json
```

Without `--dart-define-from-file=env.json` the app still runs, but the meeting spot box falls back to plain typing.

To build an APK:

```
flutter build apk --dart-define-from-file=env.json
```

The emulator needs internet for Firebase, the Inter font and the weather. For Near me on an emulator, set a location in the emulator's extended controls first.

## Tests

```
flutter test
```

The tests don't need internet or Firebase. They cover:

- Join and leave, using the in memory repository (only your own spot changes, the host can't leave, cancelled hikes can't be joined)
- Gear claim, pack, unclaim and remove rules, including claiming something someone else already has
- Manage hike and cancel hike are host only, and cancelled hikes leave the lists
- The crew chat
- The difficulty rule, the search filter and the Saved chip
- Turning a hike into a Firestore document and back
- Google Places autocomplete, details and nearby search parsing, the session token and the maps link
- Place photos: reading the photo and its credit, the trail photo winning over the meeting spot's, one lookup per place, and falling back to the stock photo
- Picking a trail: closest parking becomes the meeting spot, the round trip miles, the climb math (with real bumpy Mt Rubidoux height data), and what happens with no parking or no walking route
- Open-Meteo and NWS parsing, the GO, CHECK and ALERT rules, and the weather repository with a fake internet (alerts, the NWS backup forecast, and spots outside the US)
- Near me distance sorting and the share text
- Sign up rules and the Firebase error messages

## Project layout

```
lib/
  main.dart          starts Firebase and sets up the providers
  firebase_options.dart   made by flutterfire configure
  theme/             colors, fonts and widget styles
  models/            Hike, GearItem, AppUser, ChatMessage, plus the parsing and rules for
                     places, weather, alerts, search, distance and sharing (no network code)
  data/              Firebase Auth, the Firestore repository, the in memory test repository,
                     and the Places, Open-Meteo, NWS and location services
  providers/         app state: auth, hikes, gear, chat, weather, place search and near me
  screens/           full screens
  widgets/           pieces of screens, like the hike card, gear tab and chat tab
test/                unit tests with saved API answers and the in memory repository
firestore.rules      the Firestore security rules
env.example.json     the shape of env.json with an empty key
```

## Packages

- **provider** for app state
- **google_fonts** for Inter
- **intl** for formatting dates and times
- **http** to call Google Places, Open-Meteo, the National Weather Service and the OpenStreetMap routing server
- **firebase_core** to connect to Firebase
- **firebase_auth** for email and password accounts
- **cloud_firestore** for the shared live database
- **url_launcher** to open the meeting spot in the maps app
- **share_plus** for the share button on Hike details
- **geolocator** for the Near me chip's location and permission prompts
