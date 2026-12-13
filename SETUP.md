# Tracen Restaurant: setup for developers

Built from the Figma file "Milestone 1".

## 1. Get the pictures (do this first)

    python tool/fetch_assets.py

(Use `python3` on Mac or Linux.) The Figma links expire about 7 days after
12 December 2026, so run this soon and keep the files. After that, export the
pictures from Figma into `assets/images/`, using the names in
`tool/fetch_assets.py`. Missing pictures show as purple placeholders.

## 2. Easiest: open it on your phone through GitHub

Nothing to install except Git and VS Code.

1. Open this folder (the one containing `pubspec.yaml`) in VS Code.
2. Open Source Control (Ctrl+Shift+G), choose **Publish to GitHub**, sign in,
   and pick **public** (free GitHub Pages needs a public repository).
3. On github.com open the repository, then **Settings > Pages**, and set
   **Source** to **GitHub Actions**.
4. Open **Actions > Publish web version > Run workflow**.
5. When it turns green, open
   `https://YOUR-USERNAME.github.io/YOUR-REPOSITORY/` on any phone or computer.

A public repository and page can be seen by anyone, including the pictures.

For an installable Android app, open **Actions > Build Android APK**, download
`tracen-restaurant-apk`, unzip it and open the `.apk` on your Android phone
(you will be asked to allow installing from that source). This one also works
with a private repository.

## 3. Run it from VS Code

1. Install Flutter (https://docs.flutter.dev/get-started/install) and the
   **Flutter** extension in VS Code.
2. In the VS Code terminal, in this folder:

       flutter create . --platforms=web,android --project-name tracen_restaurant
       flutter pub get
       flutter run -d chrome

`flutter create` adds the platform folders and keeps the existing code. For an
Android phone instead, install Android Studio (for the Android SDK), turn on USB
debugging on the phone, plug it in and use `flutter run`.

## What works

Sign in (any valid email and any password), four tabs with swipe, dish search and
world filters, dish upgrades and quantity, cart, checkout with pickup or dine-in,
walk-in check-in, notifications, reminders, cancelling a booking, table booking with a seat
map, confirmed ticket, saved menus, light/dark switch.

To see the "Time slot unavailable" screen, pick **7:00 PM** and press Book Now.

## Page 2 of the Figma ("UI UX Polish")

The new flows were added. The restyled versions of the older screens were not
applied, because the Figma request limit was reached; they keep the page 1 look.

## Demo only

No server or database: nothing is saved after the app closes. No real accounts,
payments or reminders. The QR code is the picture from the design.

## Differences from the Figma design

- The phone's own status bar is used instead of the drawn one.
- Icons are the closest built-in Material icons.
- The calendar starts from today, so past dates cannot be booked.
- The Reminder Set screen could not be read and follows the other confirmation screens.
- New screens have a back button and, on the cart, a remove button.
- The Astral dish page could not be read: its description and second upgrade are placeholders.
- Fixed a typo on the ticket ("at at").
