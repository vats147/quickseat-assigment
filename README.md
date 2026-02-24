# QuickSeat - Table Reservation System

QuickSeat is a Flutter app I built for restaurant staff to manage table reservations. It uses Riverpod for state management and Firebase Firestore for real-time database syncing, plus it's got a pretty clean, modern UI.

**Video Walkthrough:**
Check out my video explanation of the app here:
[https://drive.google.com/file/d/18QoJq32SzyRH2jJFvz368t8ELg5eqd7H/view?usp=sharing](https://drive.google.com/file/d/18QoJq32SzyRH2jJFvz368t8ELg5eqd7H/view?usp=sharing)

## How to Run It

### What you need:
- Flutter SDK (3.10+.0 recommended)
- Firebase CLI (`firebase-tools` installed via npm)

### Setup Steps
1. **Clone the repo** and open the folder.
2. **Install packages:**
   ```bash
   flutter pub get
   ```
3. **Connect Firebase:**
   You'll need to link it to your own Firebase project (with Firestore and Email/Password Auth enabled). Use the FlutterFire CLI to generate your `firebase_options.dart` file:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
4. **Generate Riverpod code:**
   I used Riverpod Generator, so you need to run the build runner to generate the `.g.dart` files:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
5. **Run the app:**
   ```bash
   flutter run
   ```

## Key Features & How They Work

### 1. Real-Time Sync
**The Logic:** Instead of just keeping a local list of reservations, I hooked up the app straight to Firebase Firestore. I used Riverpod's `StreamProvider` so the UI listens to a live stream of the database. If anyone adds, edits, or cancels a reservation, Firestore instantly pushes the new data down the stream and the UI updates itself automatically without needing manual pull-to-refreshes.

### 2. Double-Booking Prevention
**The Logic:** To stop double bookings, I wrote an overlap checker (`isTableAvailableProvider`). When you pick a date and time, it looks at the live reservations for that specific table. If there's an existing 'Confirmed' booking within 60 minutes of the time you just picked, it blocks the table and greys it out so you can't book it.

### 3. Test Account Auto-Provisioning
**The Logic:** The spec said not to include a public registration form since this is an internal business tool. But to make testing easy, I set up the login screen to catch `user-not-found` errors from Firebase. If you try logging in with `admin@quickseat.com` (or any email) and it doesn't exist, the app quietly registers the account in the background and logs you straight in.

### 4. Waitlist Queue
**The Logic:** If a table is already booked and greyed out, you can still select it, but the submit button changes to "Join Waitlist". The reservation gets saved with a `Waitlisted` status.
Here's the cool part: I added backend logic to the `cancelReservation` function. If a confirmed reservation is canceled, the app automatically sweeps Firestore for any overlapping `Waitlisted` reservations for that exact table and instantly promotes the first one it finds to `Confirmed`.

## Challenges & How I Solved Them

### Challenge 1: Riverpod Async Streams
**Problem:** At first, I was just using a simple in-memory list so the state was synchronous. When I switched to Firestore, suddenly my data was an asynchronous `Stream`, which immediately broke my UI and my validation logic that needed the reservation list right away.
**Fix:** I wrapped the UI widgets in Riverpod's `.when(data: loading: error:)` handlers to show loading spinners while the stream initializes. For my validation logic (like checking if a table is free before submitting the form), I used `.valueOrNull` to safely grab the most recent snapshot of data without forcing the function to become async.

### Challenge 2: "Self-Collisions" When Editing
**Problem:** When I built the "Edit Reservation" bonus feature, I ran into a weird bug. If you tried to change the time of an existing reservation, my availability checker saw the original booking in the database and threw an error saying the table was fully booked... by yourself.
**Fix:** I updated the `isTableAvailable` checker to take an optional `excludeReservationId` parameter. Now, when you're editing a reservation, it passes its own ID to the checker. The algorithm skips over that specific ID when calculating overlaps, letting you slide the reservation time around smoothly without throwing false positives.
