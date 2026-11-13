# sdui_flutter

A native Flutter renderer for the server-driven UI payloads from the
[suryoaji.github.io playground](https://suryoaji.github.io/playground.html).
The same JSON that redraws the phone preview in the browser draws real
Flutter widgets here.

## Run

```bash
fvm install        # Flutter 3.29.3, pinned in .fvmrc
fvm flutter pub get
fvm flutter run    # Android, iOS, macOS or web
fvm flutter test
```

## What it does

- **Every playground preset is bundled**: 4 app themes (micro-lending, food
  delivery, travel, online learning) × 5 scenarios (home, seasonal campaign,
  experiment B, new component, form) in `assets/payloads/`. Pick one from the
  toolbar.
- **Load from the network**: paste a JSON URL or a playground share link
  (`…/playground.html#p=…`, deflate-raw + base64url). A good payload is
  cached on the device; when a fetch fails, the cached copy is shown with a
  notice, and the bundled presets are the floor, so the screen is never blank.
- **Components**: `text`, `banner`, `hero`, `section`, `grid`, `carousel`,
  `progress`, `row`, `chip`, `list`, `button`, `spacer`, `form`,
  `countdown` and `tabbar`.
- **Versioning**: app v1 can't draw `countdown`; v2 can. A type the build
  doesn't know is skipped instead of crashing. Turn on "Show skipped
  components" to see where it would have been.
- **Navigation is data**: the floating tab bar comes from the home screen and
  opens the other screens in the same payload (`"screens": { "loans": … }`).
- **Forms are data**: fields, rules and messages come from the payload
  (`required`, `minLength`, `maxLength`, `min`, `max`, `pattern`, `showIf`,
  and `error` as a string or `{ "en": …, "id": … }`). Phone fields accept
  digits only.
- **Animations**: entry (`fadeUp`, `fadeIn`, `slideLeft`, `scaleIn`, `bounce`)
  and loop (`pulse`, `shimmer`, `float`, `wiggle`), staggered by the screen's
  `stagger`. They are off when the system asks for reduced motion.
- **Light and dark**: follows the system, or pick one in the menu. In dark
  mode the payload's background is pulled towards near-black so each app
  theme keeps a hint of its colour.

Actions (`{ "type": "navigate", "to": "/loan/apply" }`) show a snackbar with
what the server asked for; a real app would route there.

## Layout

```
lib/
  main.dart                    app, theme, locales (en, id)
  screens/sdui_page.dart       shell: current screen, tab bar, toolbar
  data/payload_repository.dart bundled presets, URL/share link, cache
  sdui/
    sdui_payload.dart          payload and screen parsing
    sdui_renderer.dart         type → widget, screen list with stagger
    sdui_scope.dart            app version, action handler, form state
    sdui_animation.dart        entry and loop animations
    sdui_style.dart            hex colours, gradients, light/dark palette
    sdui_strings.dart          validation and toast copy (en, id)
    components/                the widgets, the form and the tab bar
```

The presets were exported from the playground itself, so they match it
exactly. To refresh them after the playground changes, export each theme and
preset from the editor and replace the files in `assets/payloads/`.
