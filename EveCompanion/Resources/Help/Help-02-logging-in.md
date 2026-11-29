---
id: logging-in
title: Logging In
section: Getting Started
order: 20
icon: person.badge.key
keywords: login, log in, log out, sign in, SSO, permission, scopes, needs permission, keychain, character, re-login, authorise
related: characters, your-data, troubleshooting, settings-window
summary: Connect your EVE character, and what to do when a page asks for more permission.
---
The app needs to log in to your character so it can read your skills, wallet, assets, orders, blueprints and industry jobs. You log in on CCP's own website. The app never sees your EVE password.

## Logging in

1. Choose **Character → Log In with EVE Online…** from the menu bar. Most pages also show a **Log In with EVE Online** button while you're logged out.
2. A secure login window opens with CCP's own login page. If you're already logged in to the EVE website in Safari, you only need to pick the character.
3. CCP lists what the app is asking to read. Click **Authorize**.
4. The window closes by itself and the app loads your character.

The dot at the top left of the window turns **green** and says **Connected** once you're in.

## Where the login is kept

Each character's login is stored in your Mac's **Keychain**, under your own macOS user account. It is not inside the app. If you give the app to a friend, they log in with their own character and never see yours.

All your characters' logins are kept together in **one** Keychain entry. The app reads it once when it opens. The first time, or after the app has been updated, macOS may ask for your Mac password so the app can use it. Press **Always Allow** and it won't ask again for that version, even when you add more characters.

## "Needs permission"

Sometimes a page or the character summary says **Needs permission**. A new feature needs something your login didn't approve yet, such as opening windows in the game or setting waypoints. To fix it:

1. Make sure the character is the one showing (the character tab, top left of the tabs).
2. Choose **Character → Log In with EVE Online…**, pick the same character and approve the new list. The new login replaces the old one; nothing else changes.

You only need to do this once for each new permission.

## Several characters

Logging in a different character **adds** them – it doesn't replace anyone. See [Several characters (alts)](help:characters) for switching, your main, and removing a character.

**Start Fresh…** at the bottom of the Settings panel (⌘,) logs every character out and forgets everything.
