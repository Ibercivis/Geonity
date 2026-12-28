# Running the Geonity clients locally

The web app, the admin panel and the mobile app against an API on your own machine, with a small
sample of data and **nothing copied from production**.

The API, the data and the reasoning about why no production extract is needed are in
[`Ibercivis/citsci-api`](https://github.com/Ibercivis/citsci-api), branch `federation`,
in its `LOCAL-DEV.md`. Start there:

```sh
docker compose up -d --build
docker compose exec citsci-api python manage.py seed_local
```

That gives you <http://localhost:8000> with four projects, six invented accounts and sixty
observations built from public CC0 records. Every account's password is `devpass12345`.

## Everything goes through the dev server's proxy

The API sends **no CORS headers**. A browser on `http://localhost:5173` calling
`http://localhost:8000` directly is blocked before the request is made, so both apps are
configured to call their own origin and let Vite forward it. In production the reverse proxy
does the same job for `geonity.ibercivis.es` and `geonity-backend.ibercivis.es`.

The two apps default to different places when nothing is configured, and only one of them is
dangerous. **The admin panel defaults to the live site** — `https://geonity.ibercivis.es`, which
serves the production API under `/api/` — so starting it without the file below means reading and
writing against production. Write that file first. The web app defaults to the local API, so it
either works or refuses to connect; it does not reach production by accident.

## The web app

`react/.env.development` (git-ignored):

```sh
VITE_DEV_PROXY_TARGET=http://localhost:8000
VITE_API_URL=/api-proxy/api
VITE_MEDIA_URL=http://localhost:8000
VITE_MAPBOX_TOKEN=
VITE_OBSERVATIONS_API_KEY=dev-web
```

```sh
cd react && npm ci && npm run dev
```

`VITE_OBSERVATIONS_API_KEY` must match `CLIENT_API_KEY_WEB` in the API's `compose.yaml`, which is
`dev-web`. `VITE_DEV_PROXY_TARGET` is new: `vite.config.ts` used to name one host and nothing else,
so there was no way to reach a local API. Left unset it is the host it always was.

### Signing in with an Ibercivis account

The Ibercivis citizen science sites share one sign-in service, reached over OpenID Connect; why,
and the service itself, live in
[`Ibercivis/citsci-federation`](https://github.com/Ibercivis/citsci-federation), whose stack runs
this app next to it. Two more lines in `react/.env.development` turn it on:

```sh
VITE_IBERCIVIS_ACCOUNT_ISSUER=<the service's issuer URL>
VITE_IBERCIVIS_ACCOUNT_CLIENT_ID=<the API's client id there>
```

With both set, the login page changes:

- **"Sign in with your Ibercivis account"** appears once `IBERCIVIS_ACCOUNT_ONLY` is on in the API,
  with a paragraph saying what it means: a separate Geonity account, without the projects and
  observations of an existing one. An address already in use here is refused, unless the API offers
  to link that account. With the setting off the button is hidden, so the public sees the sign-in
  page as it was until the other ways in close.
- The browser goes to the service with a PKCE challenge and comes back to
  `/auth/ibercivis/callback`. That page posts the code to the API, which redeems it with its own
  secret — the API's `LOCAL-DEV.md` has the four variables it needs. The browser never holds a
  token from the service.
- The profile page shows the identifier of the Ibercivis account, under "Ibercivis account".
- When the API offers to link an existing account (`IBERCIVIS_ACCOUNT_ONLY` in its
  `LOCAL-DEV.md`), the callback page asks before signing anybody in. "Link my account" signs in to
  that account; "No, thanks" goes back to the sign-in page and sends nothing. The step's text comes
  with the offer, in the page's language, and so does its version, which the acceptance sends back.
  Only the links to the terms of use and the privacy policy are the app's.
- When the API refuses an address already in use, the page shows the API's message: only the API
  knows whether that account still signs in with a password.
- With `IBERCIVIS_ACCOUNT_ONLY` on in the API, the person changes their email address only in their
  Ibercivis account. The API then answers `ibercivis_account_only: true` in
  `/api/users/authentication/user/`, and the profile page shows the address read-only, with a link
  to `<VITE_IBERCIVIS_ACCOUNT_ISSUER>/account`, the page of the service where the Ibercivis account
  is changed.

Without them, the button is not shown. With `IBERCIVIS_ACCOUNT_ONLY` on in the API, the profile
page still shows the address read-only, with no link.

`npm test` runs the web app's tests, with Vitest.

**The sign-in page asks the API which sign-in methods are enabled**, at
`/api/users/authentication/sign-in-options/`. With `IBERCIVIS_ACCOUNT_ONLY` on, it shows only the
Ibercivis button, and `/register` and `/forgot-password` lead to `/login`. With the setting off, or
with an API that does not have that endpoint, it shows Google, the password form, the password reset
and the "Register" link instead, and no Ibercivis button.

## The admin panel

`admin/.env` (git-ignored):

```sh
VITE_API_BASE_URL=
VITE_API_PROXY_TARGET=http://localhost:8000
VITE_API_COLUMNS_PROXY_TARGET=http://localhost:8000
VITE_API_ADMIN_FIELDS_PROXY_TARGET=http://localhost:8000
VITE_MAPBOX_TOKEN=
VITE_GOOGLE_CLIENT_ID=
```

```sh
cd admin && npm install && npm run dev
```

Sign in as `rosa@geonity.invalid`, which is the staff account that owns the sample projects: the
panel's listings are staff-only, so a volunteer account sees nothing.

To sign in with an Ibercivis account, add the same two variables the web app reads:

```sh
VITE_IBERCIVIS_ACCOUNT_ISSUER=https://broker.localtest.me:8443/realms/citsci
VITE_IBERCIVIS_ACCOUNT_CLIENT_ID=geonity
```

The panel's callback page is `<admin panel>/auth/ibercivis/callback`. The API accepts it only when
`IBERCIVIS_ACCOUNT_ADMIN_PANEL_REDIRECT_URI` names it, and the Ibercivis sign-in service accepts it
only when the `geonity` client lists it. The panel sends that URL with the code, so
the API can tell the panel from the web app. If a Geonity account already has the same email, the
panel asks whether to link the two accounts, with the text the API sends, as the web app does.

The login page shows the same sign-in methods as the web app's sign-in page, by the rule above.

Signing out of the panel deletes the API's token. After an Ibercivis sign-in, it also ends the
Ibercivis session, as the web app does, and the service then returns to the web app's home page.

## Maps

Both apps draw their maps with Mapbox GL, which needs an access token. Without one every other
screen works and the map area stays blank — the admin panel says so in words, the web app logs it
to the console. Any token from a free Mapbox account, in `VITE_MAPBOX_TOKEN`, is enough.

## The mobile client

The app asks the API which ways to sign in are open, and shows those. So a change of the API's
settings changes the sign-in screen of the builds already installed. `STORE-REVIEW.md` tells the
stores' reviewers about it.

### Before the first build

**This app builds with Flutter 3.38.x, and no other release line.** The current stable cannot build
it: Flutter raised its minimum to AGP 9.1.1 and `android/` pins AGP 8.11.1 with Gradle 8.14, and
`flutter_quill` 11.5.0 stopped compiling against the framework in 3.44.0. Only the tests on
GitHub check this, so a `flutter` from `PATH` is a coin toss — point at a 3.38.x SDK explicitly.

A `pub get` on the wrong SDK rewrites `characters`, `material_color_utilities`, `meta`,
`vector_math`, `matcher` and `test_api` in `pubspec.lock`. Those six are pinned by the Flutter SDK
itself, so a diff that touches them is this project's SDK version being changed by accident. Revert
it; do not commit it.

`lib/config/secrets.dart` has to exist: copy `lib/config/secrets.example.dart` over it. The map
stays blank without a Mapbox token, as above, and `observationsApiKey` has to be `dev-mobile`
locally — that is `CLIENT_API_KEY_MOBILE` in the API's `compose.yaml`, and the API refuses to
create an observation whose `X-Api-Key` matches neither of its two client keys.

`API_BASE_URL` points the app at a local API:

```sh
cd flutter
flutter run --dart-define=API_BASE_URL=http://geonity-api.localhost:8080
```

### What the app asks the API

Every request sends `X-Citsci-App: geonity/<version>+<build>`, with the version in `pubspec.yaml`.
The API answers in a different way to a build that does not send it.

**At launch, `GET /api/minimum-app-build/`.** A build with a lower number than `minimum_build` shows
"Geonity has a new version" and stops there. It sends no observation kept on the phone: the new
version does.
If the API does not answer within five seconds, or has no such route, the app starts as usual.

**On the sign-in screen, `GET /api/users/authentication/sign-in-options/`.**

- `ibercivis_account_only` is `false`, or there is no answer: the screen shows the email and
  password, the registration, the password reset and, on Android, Google.
- It is `true`, and `app_sign_in` is not null: the screen shows the button "Sign in with your
  Ibercivis account" alone.
- It is `true`, and `app_sign_in` is null: the screen shows the same as with `false`, but the API
  refuses those ways in. The API needs the configuration of the Ibercivis sign-in.
- `app_sign_in` says where the app opens that sign-in, so the address is not in the build.

**To use the Ibercivis account before it is the only way in, press and hold the logo** on the
sign-in screen. The button appears at the bottom of the screen. If `app_sign_in` is null, a message
says that this server does not have that sign-in.

If the API offers to link an account that already exists, the app asks in a dialog, as the web app
does. The dialog shows the text that the API sends. So does a refusal.

### Signing in with an Ibercivis account from the app

What happens when the button is pressed:

- The sign-in happens in the **system browser** — a Custom Tab on Android, an
  `ASWebAuthenticationSession` on iOS — and never in a WebView. `flutter_appauth` puts the PKCE
  challenge in the request and keeps the verifier.
- The browser hands the authorization code back at `es.ibercivis.geonity:/oauth2redirect`, a scheme
  of the app's own, registered in `android/app/build.gradle.kts` and in `ios/Runner/Info.plist`.
- The app sends that code, the verifier and that redirect URI to
  `POST /api/users/auth/ibercivis/`, and stores the `key` it gets back. **The client secret and the
  ID token stay on the API**; the app reads neither.

So the API has to serve that callback as well as the web app's, and it is told both — see
`IBERCIVIS_ACCOUNT_MOBILE_REDIRECT_URI` in the API's `LOCAL-DEV.md`. A `redirect_uri` outside the
two is refused before the code is redeemed.

**Signing out leaves the browser session alone.** The app forgets its `key`, and the service's own
session survives in the system browser — so the next sign-in may not ask for a password again. That
is the browser's session, not this app's, and nothing here ends it.

### Reaching the service from a device

The sign-in service is served over **HTTPS**, at a name under `localtest.me` and with a certificate
from the local stack's own certificate authority; the API is at a name under `.localhost`, over
plain HTTP. The ID token names the issuer the API expects, so **the app has to reach the service at
that same string** — not at some other address for the same host.

Two things have to hold wherever the app runs. Both names have to resolve to the machine the stack
runs on; and that certificate authority has to be trusted both by the system browser, which shows
the sign-in page, and by the app itself, which fetches the service's discovery document. The
certificate is `proxy/data/ca/root.crt` in
[`Ibercivis/citsci-federation`](https://github.com/Ibercivis/citsci-federation), whose README says
how a Mac trusts it — a simulator or an emulator keeps a store of its own and inherits nothing from
the Mac.

- **An iOS simulator** shares the Mac's network stack and resolver: `localtest.me` resolves to the
  loopback through public DNS, and macOS resolves every name under `.localhost` to it as well. The
  command above works as it stands, once the authority is trusted on the simulator.
- **An Android emulator** reaches its own loopback rather than the Mac's, so the host's two ports
  have to be forwarded onto it, and `geonity-api.localhost` put in its `hosts` file, which an image
  without Google Play allows:

  ```sh
  adb reverse tcp:8443 tcp:8443   # the sign-in service
  adb reverse tcp:8080 tcp:8080   # the API
  adb root && adb remount
  adb shell "echo '127.0.0.1 geonity-api.localhost' >> /system/etc/hosts"
  ```

  `localtest.me` needs no line of its own: public DNS already answers for it. Plain HTTP to the API
  is allowed in debug builds only, by `android/app/src/debug/res/xml/network_security_config.xml`;
  a release build still refuses it.
- **A physical device** needs the same two things, and gets them without rooting anything. See
  below: that is the path this section was written from.

#### On a physical Android device

Run once, with the device on wireless `adb`. Nothing here needs root.

The API has to be served at a name the phone can resolve. `.localhost` is not one — Android
answers `unknown host` for it, where `localtest.me` is public DNS pointing at the loopback and
resolves anywhere. The stack in
[`Ibercivis/citsci-federation`](https://github.com/Ibercivis/citsci-federation) takes the address
from the shell for this one run, so nothing about it changes for everybody else:

```sh
GEONITY_API_BASE_URL=http://geonity-api.localtest.me:8080 pnpm apps:up
```

Then put the two ports on the phone's own loopback, which is where both names now resolve:

```sh
adb reverse tcp:8443 tcp:8443   # the sign-in service
adb reverse tcp:8080 tcp:8080   # the API
```

Then install the stack's certificate authority as a **user** certificate on the phone:
`proxy/data/ca/root.crt` from
[`Ibercivis/citsci-federation`](https://github.com/Ibercivis/citsci-federation), pushed to the
device and installed under Settings → Security and privacy → More security and privacy →
Encryption and credentials → Install a certificate → CA certificate. It appears as *Caddy Local
Authority*. Installing it needs the screen lock's PIN, so it is a person's step and not a script's.

A user certificate is ignored by an application unless it opts in, which
`android/app/src/debug/res/xml/network_security_config.xml` does for debug builds only. Chrome
trusts one without being asked, so the sign-in page would have loaded either way; the call that
fails without it is this app's own fetch of the discovery document, which goes over the platform's
HTTP stack.

Finally, build with the API on the same name the stack now serves:

```sh
cd flutter
flutter run --dart-define=API_BASE_URL=http://geonity-api.localtest.me:8080
```

Two things to expect while testing, neither of them a defect. The sign-in service ends the
authorization attempt after a few minutes, so a slow run gets *"Your login attempt timed out"* and
has to start again. And once it has signed you in, it keeps that session in the browser: the next
attempt returns a code without showing a page at all, which is the browser's session rather than
this app's.

**The two paths above it are still unexercised.** The iOS simulator and the Android emulator were
not run; only this one was, on a Pixel 9a.

## The test suites

`.github/workflows/tests.yml` runs both suites on every pull request into `federation`. The admin
panel has no tests. Neither suite needs the API.

The web app, with Node 24:

```sh
cd react && npm ci && npm test
```

The mobile app, with Flutter 3.38.5:

```sh
cd flutter
cp -n lib/config/secrets.example.dart lib/config/secrets.dart
flutter pub get --enforce-lockfile
flutter test
```

A fresh clone does not have two things that the mobile app's tests need:

- **That version of Flutter.** It is the release that `flutter/.metadata` records. "Before the first
  build" above says why a later release line does not work. `--enforce-lockfile` stops with an error
  if the Flutter in use would change `pubspec.lock`.
- **`lib/config/secrets.dart`**, which git ignores. The values in the example file are enough: the
  tests use none of them. `cp -n` keeps the file if you already have one.

`flutter test` also prints *"unable to find directory entry in pubspec.yaml"* for
`assets/changelog/debug/`, which git ignores too. The tests pass without that directory.

## Known issues

- The web app's `vite.config.ts` warns that `__dirname` is unsupported by Vite's future native
  config loader. Pre-existing and harmless.
