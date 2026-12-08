<!-- ═══════════════════════════════ HERO ═══════════════════════════════ -->
<p align="center">
  <a href="https://suryoaji.github.io/playground.html"><img src="./.github/assets/header.svg" width="100%" alt="sdui-flutter. One JSON payload, real Flutter widgets, no app release."/></a>
</p>

<h1 align="center">
  sdui-flutter <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Activities/Puzzle%20Piece.png" width="40"/>
</h1>

<p align="center">
  <a href="https://suryoaji.github.io/playground.html">
    <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=22&duration=2800&pause=700&color=FB923C&center=true&vCenter=true&width=720&lines=%F0%9F%A7%A9+Server-driven+UI%2C+rendered+natively;%F0%9F%93%A6+20+bundled+presets+%C2%B7+15+components;%F0%9F%94%97+Paste+a+playground+share+link;%F0%9F%9B%A1%EF%B8%8F+Unknown+components+skipped%2C+never+crash;%F0%9F%8C%97+Light%2C+dark+%26+reduced+motion" alt="Typing SVG"/>
  </a>
</p>

<p align="center">
  <a href="https://suryoaji.github.io/playground.html"><img src="https://img.shields.io/badge/Live%20Playground-FB923C?style=for-the-badge&logo=googlechrome&logoColor=white"/></a>
  <img src="https://img.shields.io/badge/Flutter%203.29.3-02569B?style=for-the-badge&logo=flutter&logoColor=white"/>
  <img src="https://img.shields.io/badge/Dart%203.7-0175C2?style=for-the-badge&logo=dart&logoColor=white"/>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white"/>
  <img src="https://img.shields.io/badge/iOS-000000?style=flat-square&logo=apple&logoColor=white"/>
  <img src="https://img.shields.io/badge/macOS-1c1b19?style=flat-square&logo=macos&logoColor=white"/>
  <img src="https://img.shields.io/badge/Web-4285F4?style=flat-square&logo=googlechrome&logoColor=white"/>
  <img src="https://img.shields.io/badge/Locales-EN%20%C2%B7%20ID%20%F0%9F%87%AE%F0%9F%87%A9-683D87?style=flat-square"/>
</p>

<!-- ═══════════════════════════════ ABOUT ═══════════════════════════════ -->
<h2><img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Mobile%20Phone.png" width="32"/> What Is This</h2>

A native Flutter renderer for the server-driven UI payloads from the
[suryoaji.github.io playground](https://suryoaji.github.io/playground.html).
The same JSON that redraws the phone preview in the browser draws real Flutter
widgets here. Change the payload on the server, and the app's home screen,
campaign banners, forms and tab bar change with it, with no store release.

```json
{
  "type": "hero",
  "title": "Business loan up to Rp 10 juta",
  "subtitle": "Decision in minutes for active partners",
  "emoji": "💸",
  "colors": ["#6d28d9", "#c026d3"],
  "action": { "type": "navigate", "to": "/loan/apply" },
  "animation": "scaleIn"
}
```

<table>
<tr>
<td align="center" width="25%">
<img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Activities/Puzzle%20Piece.png" width="44"/><br/>
<b>15 components</b><br/><sub>From <code>text</code> to <code>tabbar</code></sub>
</td>
<td align="center" width="25%">
<img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Package.png" width="44"/><br/>
<b>20 presets</b><br/><sub>4 app themes × 5 scenarios</sub>
</td>
<td align="center" width="25%">
<img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Activities/Sparkles.png" width="44"/><br/>
<b>9 animations</b><br/><sub>5 entry · 4 loop</sub>
</td>
<td align="center" width="25%">
<img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Shield.png" width="44"/><br/>
<b>0 blank screens</b><br/><sub>Network → cache → bundled</sub>
</td>
</tr>
</table>

<!-- ═══════════════════════════════ FEATURES ═══════════════════════════════ -->
<h2><img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Travel%20and%20places/High%20Voltage.png" width="32"/> Features</h2>

<table>
<tr>
<td width="50%" valign="top">

### 📦 Every preset bundled
4 app themes (micro-lending, food delivery, travel, online learning) × 5
scenarios (home, seasonal campaign, experiment B, new component, form) in
`assets/payloads/`. Pick one from the toolbar.

</td>
<td width="50%" valign="top">

### 🔗 Load from the network
Paste a JSON URL or a playground share link (`…/playground.html#p=…`,
deflate-raw + base64url). A good payload is cached; when a fetch fails the
cached copy shows with a notice, and bundled presets are the floor.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 🛡️ Versioning without crashes
App v1 can't draw `countdown`; v2 can. A type the build doesn't know is
skipped, not fatal. Turn on **Show skipped components** to see where it
would have been.

</td>
<td width="50%" valign="top">

### 🧭 Navigation is data
The floating tab bar comes from the home screen and opens the other screens
in the same payload (`"screens": { "loans": … }`).

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 📝 Forms are data
Fields, rules and messages come from the payload: `required`, `minLength`,
`maxLength`, `min`, `max`, `pattern`, `showIf`, and `error` as a string or
`{ "en": …, "id": … }`. Phone fields accept digits only.

</td>
<td width="50%" valign="top">

### 🎞️ Animations & theming
Entry (`fadeUp`, `fadeIn`, `slideLeft`, `scaleIn`, `bounce`) and loop
(`pulse`, `shimmer`, `float`, `wiggle`), staggered per screen, off under
reduced motion. Light/dark follows the system, and dark mode keeps a hint of
each theme's colour.

</td>
</tr>
</table>

Actions (`{ "type": "navigate", "to": "/loan/apply" }`) show a snackbar with
what the server asked for; a real app would route there.

<!-- ═══════════════════════════════ COMPONENTS ═══════════════════════════════ -->
<h2><img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Toolbox.png" width="32"/> Components</h2>

<p align="center">
  <img src="https://img.shields.io/badge/text-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/banner-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/hero-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/section-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/grid-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/carousel-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/progress-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/row-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/chip-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/list-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/button-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/spacer-FB923C?style=flat-square"/>
  <img src="https://img.shields.io/badge/form-7c3aed?style=flat-square"/>
  <img src="https://img.shields.io/badge/tabbar-7c3aed?style=flat-square"/>
  <img src="https://img.shields.io/badge/countdown%20(v2)-db2777?style=flat-square"/>
</p>

<!-- ═══════════════════════════════ HOW IT WORKS ═══════════════════════════════ -->
<h2><img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Gear.png" width="32"/> How It Works</h2>

```mermaid
flowchart LR
    A[JSON URL or<br/>share link] --> R[PayloadRepository]
    C[(Device cache)] --> R
    B[Bundled presets] --> R
    R --> P[SduiPayload<br/>screens + stagger]
    P --> W[SduiRenderer<br/>type → widget]
    W --> S[SduiScope<br/>app version · actions · form state]
    S --> UI[Flutter widgets]
```

<details>
<summary><b>📁 Project layout</b></summary>
<br/>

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

</details>

<!-- ═══════════════════════════════ RUN ═══════════════════════════════ -->
<h2><img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Travel%20and%20places/Rocket.png" width="32"/> Quick Start</h2>

```bash
fvm install        # Flutter 3.29.3, pinned in .fvmrc
fvm flutter pub get
fvm flutter run    # Android, iOS, macOS or web
fvm flutter test
```

<!-- ═══════════════════════════════ PLAYGROUND ═══════════════════════════════ -->
<h2><img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Activities/Video%20Game.png" width="32"/> Try It in the Browser</h2>

<table>
<tr>
<td width="50%" valign="top">

### 🧩 [Edit a payload](https://suryoaji.github.io/playground.html)
Change the JSON and the phone redraws on iPhone, Pixel and a foldable, in
light and dark.

</td>
<td width="50%" valign="top">

### 📲 Open it here
Hit **Share** in the playground, paste the link into this app's
**Load a payload** dialog, and the same screen draws in Flutter.

</td>
</tr>
</table>

<!-- ═══════════════════════════════ CTA ═══════════════════════════════ -->
<h2 align="center">
  Built by Suryo Aji
  <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/People/Technologist.png" width="32"/>
</h2>

<p align="center">
  <a href="https://github.com/suryoaji"><img src="https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white"/></a>
  <a href="https://suryoaji.github.io"><img src="https://img.shields.io/badge/Portfolio-FB923C?style=for-the-badge&logo=googlechrome&logoColor=white"/></a>
  <a href="https://linkedin.com/in/suryoajiw"><img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white"/></a>
</p>

<img src="./.github/assets/footer.svg" width="100%" alt="Same JSON, two renderers. suryoaji.github.io/playground"/>
