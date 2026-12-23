# Venkatesh & Shynica · Wedding Invitation

An animated wedding invitation website built with **Flutter Web**, in the
red-and-gold theme of the printed invitation card.

## The experience

1. **Royal doors & wax seal**: guests tap the gold "V&S" seal. It breaks,
   the doors swing open in 3D, and velvet curtains part. The background
   music starts at the same moment.
2. **Save the date**: the couple's illustration in a glowing gold frame, with
   rotating light rays, a shine that passes over it, and a 3D tilt that
   follows the mouse.
3. **Families & names**: both families and the line from the printed card;
   the couple's names appear as if written by hand.
4. **Scratch to reveal**: a gold foil heart. Scratching it reveals the date
   with a confetti burst.
5. **Countdown**: rolling digits counting to 18 Feb 2027, 8:30 AM IST.
6. **Celebrations**: Betrothal (Wed 17 Feb, 7:34 PM onwards) and Wedding
   (Thu 18 Feb, 8:30 – 9:30 AM), both at P.S. Kumarasamy Raja Thirumana
   Mandapam, near Sokkar Kovil, Rajapalayam. Each has **Get directions**
   (the venue's Google Maps link) and **Add to calendar** buttons.
7. **Calendar**: February 2027, with a heart that beats on the wedding day.
8. **RSVP & Guestbook**: accept or decline, guest count and wishes, plus
   "Send on WhatsApp".
9. **Footer**: closing blessing, "With best compliments from Relatives &
   Friends, Milo", and "Share the invitation" on WhatsApp.

Rose petals and gold sparkles drift across the whole page. A gold bar at the
top shows how far the guest has scrolled.

## Editing the details

Names, parents, dates, times and venues all live in
[`lib/data/wedding_details.dart`](lib/data/wedding_details.dart).

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

## Deploy to Firebase Hosting

The project is set up for Firebase Hosting (`firebase.json`, `.firebaserc`).

### One-time setup

1. Create a project at https://console.firebase.google.com. Its ID should
   be `venkatesh-shynica-wedding`; if that ID is taken, put your project's
   ID in `.firebaserc`.
2. Install the CLI and sign in:

   ```bash
   npm install -g firebase-tools
   firebase login
   ```

### Deploy from your computer

```bash
flutter build web --release --wasm --no-web-resources-cdn
firebase deploy --only hosting
```

The site goes live at `https://<project-id>.web.app`.

`--wasm` builds Flutter's WebAssembly renderer, which draws on a background
thread so taps and scrolling stay smooth. Browsers without WebAssembly GC
support (for example Safari before 18.2) automatically get the JavaScript
version from the same build. `firebase.json` sends the cross-origin
isolation headers this renderer needs to use its background thread.

### Deploy automatically from GitHub (optional)

`.github/workflows/firebase-hosting.yml` builds and deploys on every push to
the `claude/venkatesh-shynica-wedding` branch, to the
`venkatesh-shynica-wedding` project only, so it never touches the Anish &
Mejo site. To set it up, run this once from your computer on this branch:

```bash
firebase init hosting:github
```

It creates the `FIREBASE_SERVICE_ACCOUNT_VENKATESH_SHYNICA_WEDDING` secret in
this repository. When it asks whether to overwrite any files, answer **No**.
If your project ID is different, change `projectId` and the secret name in
the workflow too.

## PDF invitation

`pdf/Venkatesh_Shynica_Wedding_Invitation.pdf` is a 7-page version of the
website for guests who prefer a file they can open from WhatsApp. It is sized for
phone screens, and its buttons work: Get directions, Add to calendar and
RSVP on WhatsApp.

To rebuild it after changing `tool/invitation_pdf/invitation.html` (needs
Node.js and Playwright):

```bash
node tool/invitation_pdf/build_pdf.js https://your-site.web.app
```

The website address is optional; when given, an "Open the website" button
is added to the RSVP page.

## Notes

- **Wishes and RSVPs are stored only in each guest's own browser.** To
  collect them in one place, a backend is needed (for example Firebase
  Firestore). Until then, the "Send on WhatsApp" button lets guests send
  their RSVP straight to you.
- The background music is Saayaali (`assets/audio/saayaali.mp3`), trimmed
  to start at 0:17 and re-encoded at 128 kbps. It fades in when the seal is
  tapped and loops from that point. To change the song, replace the file and
  keep the same name.
- The save-the-date picture comes from `tool/artwork/couple_photo.webp`;
  the V&S app icons are drawn by `tool/artwork/artwork.html`. After
  changing either, run `node tool/artwork/render.js`.
- Fonts (Great Vibes, Parisienne, Cinzel, Cormorant Garamond) are bundled
  under the SIL Open Font License.
