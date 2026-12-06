# Avon Registration App

A Flutter registration flow built as a developer-transition learning project. The UI is implemented milestone by milestone from four prepared Figma designs, each one adding more registration features on top of the last.

## Project status

**Version 4 — Complete registration** (all four UI milestones done), now with Firebase Authentication wired in:

| Version | Scope | Status |
|---|---|---|
| 1 — Basic | Email, password, create-account action, terms/privacy links, login link | Done |
| 2 — Standard | Adds full name, password visibility toggle, password guidance, terms acceptance | Done |
| 3 — Enhanced | Adds Apple/Google sign-in entry points, optional phone number (with a real country picker), password-strength feedback | Done |
| 4 — Complete | Adds email/phone method selector, recovery phone, confirm password, password requirements checklist, marketing consent, supporting guidance | Done |

**Auth (Firebase) — done:**
- Email/password sign-up: creates a real Firebase account, saves the full name as the display name, and sends a verification email.
- Login screen: email/password sign-in, forgot-password reset email, and a "Create one" link back to registration.
- Session handling: an auth gate in `main.dart` sends signed-in users straight to Home and signed-out users to Registration, and signing out returns there on its own.
- Google sign-in: the "Continue with Google" button signs in with a Firebase credential. (Needs the Android SHA-1 registered in the Firebase console — if sign-in fails with ApiException 10, that is the missing step.)
- Phone sign-up: the Phone tab sends a verification code by SMS and a code screen completes sign-in. Needs Phone sign-in enabled in the Firebase console, and a real phone to receive the SMS.
- Home: shows the signed-in name and email, the email-verification state (with a resend link), and a Log out that really signs out.
- Help / Terms / Privacy now open dialogs instead of doing nothing.

**Still to do:** Apple sign-in (needs Apple Developer setup — a Service ID and key in the Firebase console). The native Android applicationId / iOS bundle id are still the Flutter template defaults; renaming them needs a `flutterfire configure` re-run so Firebase keeps matching the app.

## Project structure

```
lib/
  main.dart                          # App entry point + auth gate
  firebase_options.dart              # Generated Firebase config
  screens/
    registration/
      registration_screen.dart       # Registration form (Version 4)
      phone_verification_screen.dart # 6-digit SMS code entry
    login/
      login_screen.dart              # Sign-in + forgot password
    home/
      home_screen.dart               # Account home after sign-in
  widgets/
    aven_text_field.dart              # Shared styled text input
    aven_primary_button.dart          # Shared primary action button
    aven_checkbox_row.dart            # Shared checkbox + rich-text label row
    aven_social_button.dart           # Shared Apple/Google entry-point button
  theme/
    app_colors.dart                   # Shared color tokens
    app_text_styles.dart              # Shared text styles
```

## Getting started

Requirements: a stable Flutter SDK install (`flutter --version` to check) with iOS and/or Android tooling set up.

```bash
flutter pub get      # install dependencies
flutter analyze       # static analysis
flutter test          # run tests
flutter run            # run on a connected device or simulator
```

## Git workflow

- `main` is the stable branch.
- Each design milestone lives on its own branch: `version-1-basic`, `version-2-standard`, `version-3-enhanced`, `version-4-complete`.
- Branches are merged via Pull Request; history is not rewritten or force-pushed.

## Notes

- Dependencies are kept minimal — `google_fonts` (Figma typography), `country_picker` (international phone country/dial-code selection), `firebase_core` + `firebase_auth` (accounts), and `google_sign_in` (Google sign-in).
- See `CLAUDE.md` for the full set of working conventions (design fidelity, milestone pacing, Firebase rules, and Git permissions) followed while building this project.
