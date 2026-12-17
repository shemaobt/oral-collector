# Noridoc: Shared Widgets

Path: @/lib/shared/widgets

### Overview

- The kit: the pieces every screen is drawn with. Buttons, discs and brush
  signs; rows, tiles and cards; fields, pickers and selectors; the sheet, the
  question and the quick notice; still shapes and arriving and leaving rows; a
  screen's top and foot; and the shell. How they move:
  [ADR-0014](/docs/adr/ADR-0014-how-the-app-moves.md).
- A screen is built only from these pieces and the tokens, and a new piece
  enters here before any screen uses it:
  [ADR-0012](/docs/adr/ADR-0012-screens-use-only-kit-pieces.md).
- Presentation-only: these widgets read design tokens from
  [/lib/core/theme](/lib/core/theme) (`AppColors.of(context)`, the `const`
  scales) and localized strings from [/lib/l10n](/lib/l10n), and surface
  state owned elsewhere — they hold only local UI state (animation
  controllers, expand/collapse).

### How it fits into the larger codebase

- `AppShell` is the persistent shell wrapped around the router's
  `StatefulShellRoute` in
  [/lib/core/router/app_router.dart](/lib/core/router/app_router.dart); it
  hosts the floating bar (narrow) or the web menu (wide), and reads Riverpod
  state (role, active project, the recording session). A tab
  tap leaves a recording going (ENG-3123); only saving holds it. Sign-out,
  from the web menu or Profile, waits for the recording to end (ENG-3124). A stop from
  outside the app while the recording screen is not in view opens the save
  form over the current screen. The sign-in screens, the kit catalogue and
  `/new-storyteller` stay outside it, and the phone opens most inner screens
  over it.
- While a recording goes on (recording or paused), on the phone layout the
  shell puts `RecordingBand` above every screen that has the bar: a brick
  hand-cut button (tone `record`, size `band`) «Gravando · 3:12» with
  «Voltar», and the bar's disc wears the sound strokes. Both lead back to the
  same session through the record tab's path (ENG-3097). The screen below gets
  its own semantics container, or its route would hide the band from screen
  readers.
- The web menu is a card 232 wide, 16 from the window's top, left and bottom:
  the mark, the brick «Gravar» button (`AppButton`, tone `record`, size
  `menu`; same checks as a tab, off with no active project), then Início,
  Gravações and, for a platform admin, «Administração», each a 46 px
  `Pressable` row; the one in use is filled in ink in the kit's cut shape (none
  elsewhere). No row for Record, Projects or Profile.
  While a recording goes on, the button reads and says what the band does, is
  never off, and leads back to the same session (ENG-3108).
- The web menu's foot is one 46 px row: the person (initials, name in the muted
  colour; opens Profile through the same recording checks as a tab, whether or
  not the menu lists Profile) and the `logout` sign named «Sair». The shell's
  content is its own semantics container, so its route barrier does not hide
  the menu from a screen reader.
- The kit catalogue ([/lib/features/kit_catalogue](/lib/features/kit_catalogue)) lays out every piece beside its kit board, light and dark, in development builds only. It opens only with a session: sign in first. On the web, type `/kit` in the address bar after signing in. On a phone, `flutter run --route=/kit` goes to login and then Home when logged out, so sign in and restart with the route, or navigate to `/kit` once signed in. A release build has no such route. A new piece adds its section there.
- `SliverWidePage` holds a wide page's slivers to 1100 px of content, centred
  beside the menu; the scroll view keeps the whole width, so the wheel works
  over the gutters. Under 1140 px it changes nothing.
- `WidePageSides` gives a wide page that is not made of slivers the same two
  lines, as paddings from its own width. The page adds them inside its scroll
  view and keeps its own `start` and `end` when they are wider.
- `ScreenHeader(onClose:)` is the top of a screen one closes: nothing at the
  row's start, the close disc at its end, the title below.
- `ScreenHeader` / `ScreenHeaderSliver` are a screen's top bar.
- `EmptyState` is the shared «nothing here» placeholder; `EmptyState.sign` puts
  a brush `Sign` on the disc, `signColor` paints it, and `titleGap` moves the
  title down from the disc.
- These widgets are downstream of [/lib/core/theme](/lib/core/theme) (their
  only design dependency) and of [/lib/l10n](/lib/l10n); they do not own domain
  state, so they fit the app as a thin, reusable presentation layer over the
  feature notifiers.

### Core Implementation

- [brush_sign.dart](brush_sign.dart) draws the kit's 47 brush signs (`Sign`)
  from outlines held as text in `brush_signs.dart`, which is generated from the
  kit's `ia/s-*.svg` and never edited by hand. A `BrushSign` stands where an
  `Icon` stood: size and colour default to the `IconTheme`. `label` makes it an
  image for screen readers; with none it is skipped. `turns` rotates it («close»
  is `plus` at 0.125, «open list» is `next` at 0.25). `back` and `next` mirror
  under a right-to-left locale.
- [brush_number.dart](brush_number.dart) writes a count or the recording time
  in the kit's ten brush numbers and a colon (`Glyph`, held in
  `brush_signs.dart` and generated from `ia/n-*.svg`). `height` is multiplied
  by the text scale; width follows from each character's own width plus 0.04 of
  the height between two, or, with `tabular`, every digit takes the widest
  digit's slot (equal-width digit slots) so the width holds as digits change. Colour defaults to the text colour around it. The
  screen reader says the text, or `label` when given. Only digits and `:`
  (asserted in debug); a duration, date or size in a list stays in the text
  typeface.
- [recording_clock.dart](recording_clock.dart) is the recording time in brush
  numbers (`formatClock`, hours only from one hour on), `count` colour, `secondary`
  when `paused`, `height` 72 unless asked. It is `tabular`.
- [recording_countdown.dart](recording_countdown.dart) is the 3, 2, 1 before a
  recording: a full-screen plain background with only the number, one second
  each, growing in; `onStart` runs when the 1 ends and the number rises as it
  does, and the screen stays until its answer, then `onGone`. With less motion
  the numbers change with no animation and the time is the same.
- [sound_strokes.dart](sound_strokes.dart) paints the kit's strokes of sound
  in `color` behind its `child` (a disc of `diameter`) while `sounding`: a box
  138% of the disc, centred, under the child, no taps, no semantics, still. Not
  sounding, it paints nothing and the child stays mounted. The disc's own sign
  size is `RoundButton.signSize` (default 18).
- [call_ring.dart](call_ring.dart) is the same piece for the kit's hand-drawn
  ring that calls (`calling`); [outline_halo.dart](outline_halo.dart) is the box
  both share. `RecordButton` draws the ring when `calling` and ready, the
  microphone sign when ready or paused, the stop sign with the strokes while
  recording. Only the disc swells; the ring and the strokes stay still.
- [entrance_glass.dart](entrance_glass.dart) is the entrance's photo (shaded)
  with a sheet of frosted glass under it, down to the screen's bottom. The sheet
  starts as low as its content allows, never higher than `sheetTop` under the
  status bar and never lower than 60% of the height; as the keyboard rises it
  moves up with it, no higher than `sheetTop`. The photo fills everything above and fades under the
  sheet's edge. `children` scroll on the sheet, the photo stays. For the entrance
  only: no other screen has glass.
  `precache` decodes the sign-in photo; the startup gate awaits it. `children`
  lay out with unbounded height and are measured by intrinsic height, so a child
  that needs a bounded one, or a `LayoutBuilder`, fails.
- `EntrancePhotoPanel`, beside it, is the wide entrance's photo: 45% of the window wide, between 540 and 760, with
  rounded corners, and a glass card at its foot with the mark, the app's name
  and the tagline. It fills the height it is given. `photo` picks the picture
  (sign-in's by default).
- [app_mark.dart](app_mark.dart) is the app's mark without a frame: two colours
  in light, one (`foreground`) in dark, or `color` when given. `label` makes it
  an image for screen readers; with none it is skipped.
- [app_tile.dart](app_tile.dart) is the flat card, [row_group.dart](row_group.dart)
  stacks [app_row.dart](app_row.dart) and [app_data_row.dart](app_data_row.dart) in it.
  `RowGroup.padding` changes the card's inner padding (a list of choices uses
  18 by 2); `card: false` drops the card, so the rows sit flush with the content
  around them (the answers of a sheet's step). `AppRowKind.choice` is a row to tap that leads somewhere: at least
  56 high, its detail 2 below the title and up to two lines long.
  `AppRowKind.status` is a line that tells how something stands: at least 58
  high, a title that wraps, the detail 2 below, and `below` 10 above the bottom.
  `AppRowKind.door` is a card's only row that opens a list: at least 58 high, a
  title up to two lines, the detail 1 below. `muted` writes the title in the
  muted colour, for a stand-in such as «Sem título».
  `AppRowKind.needsYou` is a recording's row inside the needs-you block: no
  padding of its own.
- [person_row.dart](person_row.dart) is a person to pick: initials (15, weight 600) in a hand-cut disc of
  44 (pale in a sheet or window, `card` elsewhere; never sand, no shadow), the name at 17 and, 1 below it, the place at 13 in the muted colour (no
  place, no second line); at least 62 high. The one `chosen` has its name at
  weight 600 and the `check` sign at its end.
- Stateless composition is the norm; stateful widgets exist only to own an
  animation (`LeavingRow`'s fade and height). Nothing spins: the upload state
  is a sign or a word.
- All color and spacing come from theme tokens, never raw literals (enforced by
  the `obt_lints` plugin outside `lib/core/theme/**`); strings come from
  `AppLocalizations.of(context)`.
- **Text-scale resilience (ENG-178)** is built into the layout shape, not added
  as an afterthought (see Things to Know).

### Things to Know

- **The wave shows what was heard (ENG-3537)**: `WaveformVisualizer.progress`
  (0..1) draws the bars up to it in full `primary`, from the right in RTL;
  null draws none as heard.
- **The phone bar is Início, the record disc and Gravações (ENG-3035)**: equal
  sides that always show sign and word, a 68 disc with no word lifted 17 inside
  the bar's box so all of it takes taps, nothing moves on a choice. Projects and
  Profile open from Home. With no active
  project the disc is switched off and says why (ENG-3095).
- **Switching tabs away from the save form is a second way out of it
  (ENG-518).** `_AppShellState._navigateToTab` sees the form through
  `pendingRecordingDecisionProvider`. On the phone and on the web it keeps a
  recording with a session for later without asking, as «Depois» does
  (ENG-3132); only one with no session asks «Discard Recording?». The phone
  bar is hidden while the form is up (ENG-3127).
- **A save that failed leads to its failure (ENG-3556).** On the phone a tab
  tap opens the recording screen with that failure; «Salvando…» is said only
  while something is being saved.
- **A screen with a pinned foot hides the bar too.** Under 1024 on the web
  the shell drops `FloatingNavBar` while a `PinnedFoot` screen is shown, so
  the screen's own foot sits at the bottom alone; the wide layout keeps its
  menu.
- **Text-scale resilience is a contract here.** Because these widgets render on
  nearly every screen, they must survive the system `TextScaler` up to the
  app-wide **1.5× ceiling** (the global clamp in
  [/lib/main.dart](/lib/main.dart); invariant documented in
  [/lib/core/theme/docs.md](/lib/core/theme/docs.md)) without `RenderFlex`
  overflow or hidden controls. The clamp is only a ceiling — staying laid-out
  *up to* it is this layer's responsibility. The toolkit, applied consistently:
  - **Scroll-when-overflow** for centered content: `EmptyState` wraps its
    icon/title/description/action column in
    `LayoutBuilder → SingleChildScrollView → ConstrainedBox(minHeight: viewport)
    → IntrinsicHeight` (the parent's minimum height stands in for the viewport
    when the height is unbounded), so it stays centered when it fits and scrolls instead of
    overflowing when large fonts make it taller than the viewport.
  - **`Flexible` + `maxLines: 1` + `TextOverflow.ellipsis`** for labels under
    width pressure: the status-badge label and the web sidebar's brand name
    (in [app_shell/web_sidebar.dart](app_shell/web_sidebar.dart)) degrade by
    ellipsizing rather than overflowing.
  - **Fixed nav-chrome heights are intentionally preserved** (the mobile bottom
    bar / nav item in
    [app_shell/floating_nav_bar.dart](app_shell/floating_nav_bar.dart), the top in `screen_header.dart` is the exception, see below). They
    clip rather than grow, keeping the base design; content adapts *within* the
    fixed chrome. This mirrors the resilience approach in the feature screens:
    the recording flow
    ([/lib/features/recording/presentation/widgets](/lib/features/recording/presentation/widgets))
    and, since ENG-180, the profile + project widgets
    ([/lib/features/profile/presentation/widgets](/lib/features/profile/presentation/widgets),
    [/lib/features/project/presentation/widgets](/lib/features/project/presentation/widgets)).
  - `screen_header.dart` has a minimum row height that grows with the title up to
    its own 1.3× text ceiling; the back disc and each action are semantic nodes
    apart from the title's heading.
- **`UploadStatusBadge` draws a send state as a word or a sign, never a pill.**
  `compact` is the row form (check alone, word, or the 32 disc); the page form
  is the sign at 18 then the word at 15/600. No retry lives here. `queued`
  («Na fila», muted) is a file waiting its turn in a web import, `not_sent`
  («Não enviada», in `error`) one whose send stopped.
- **`HandCutRectPainter`** ([hand_cut_rect.dart](hand_cut_rect.dart)) is the
  kit's rectangle cut by hand: outline wobbles per axis by 0.012 × the short side
  (at least 0.35, at most 1.1 from a short side of 92); the combined shift of a
  point can exceed 1.1 (1.21 at 200×100, inherited from `sheetOutline`). The
  seed derives from the size (stable across rebuilds). With a `shadow` colour it paints the
  same shape shifted by `shadowOffset` (default 3 right, 4 down; 2 and 3 for
  small pieces), no blur, in physical directions so RTL does not flip it. Colours
  come from the caller; only pressable pieces pass a shadow.
- [screen_tip.dart](screen_tip.dart) wraps the control it points at: while
  `due`, and only with the control whole on screen and nothing on top of its
  page, it opens over the whole app a dark ground with an opening around the
  control, a pulsing outline and a balloon. The button, a tap outside the
  balloon and the system back close it and call `onClosed`.
- [app_rule.dart](app_rule.dart) is the kit's 1 px rule in the border colour,
  full width; it separates rows inside a sheet or card.
- `RoundButtonSize.player` (`DiscSize.player`) is a disc of 52, for the play
  button of the recording player; the other discs are 32, 44, 56, 68 and 96.
- `RoundButton.sign` takes `signColor` (the sign's colour when not the disc's
  own, as the brick microphone of a paused recording) and `turns` (rotates the
  sign, as `BrushSign` does:
  «close» is `plus` at 0.125) and `RoundButtonTone.onCard`, the pale disc for
  a button that sits on a card or sheet.
- **`AppDisc` is the kit's disc cut by hand** ([app_disc.dart](app_disc.dart),
  [hand_cut_disc.dart](hand_cut_disc.dart)): one closed curve scaled to the
  diameter, sign at 46%. The tone says what the disc tells (fill and sign); the
  printed shadow (the same outline 3.7% right and 4.2% down, no blur, physical
  directions so RTL does not flip it) is painted only when `pressable` is set,
  never when `enabled` is false (the disc is then at 40%), and never inside a
  piece that already paints one (`PrintedShadowScope`, which a piece with a
  printed shadow puts around its child). Shadow colours: `PrintedShadows`.
- **`Pressable` and `PressLook` are the app's answer to a touch**
  ([pressable.dart](pressable.dart)): held, the piece shrinks by `MotionScale`'s
  `pressScale` over `pressIn` and darkens by the same amount; let go, it springs
  back over `pressOut` with `pressBack`. With less motion it only darkens. `Pressable` keeps `InkWell`'s focus, Enter and
  Space, cursor and tap target, and shows nothing when it has nothing to do.
  `still` keeps the focus and the keys but never presses, for a piece with
  nothing to do that must stay in the Tab order.
  It follows the pointer, not Material's pressed state, so it answers at once in
  scroll views. `RoundButton`, `RecordButton` and the button pieces use it; the theme turns the spreading ink
  off everywhere (`NoSplash`).
- **`SlabCard` is the kit's dark block** ([slab_card.dart](slab_card.dart)): a
  hand-cut sheet (no printed shadow) in `primary`, `sand` in dark, with a brush
  title and `SlabRow`s (an `int` count in brush in one column, 32 at text scale 1 or as wide as the widest count, so the words line up
  across rows; words, action word and chevron). The
  line between rows is the ink at 16% (22% in dark), none after the last.
  **`StatTile`** ([stat_tile.dart](stat_tile.dart)) is a project or platform
  number: runs of
  digits in brush, the rest as small text, and one semantic label (the value and
  the word, or the screen's own `semanticLabel`). It can end in the `next` sign
  (`opens`) and take an `onTap`: the whole tile is then one button with the
  press of `Pressable`, and the screen reader hears the same label as an
  action. A `padding` replaces the tile's own, including the narrower end
  padding that `opens` sets. The value scales down to fit a narrow tile, never cut or
  wrapped; the word wraps, and shrinks only as much as its widest word needs (`ShrinkToWidestWord`), so no word is split. The theme's `dataTableTheme` gives every `DataTable` the kit's
  quiet heading, 46-high rows and 1 px `border` lines.
  **`AppTable`** ([app_table.dart](app_table.dart)) is the wide window's table
  on a tile: a screen passes columns (fixed width or a share) and rows of
  cells; a share that `fits` is never narrower than its heading and its widest
  plain `Text` cell, measured, and the other shares split what is left; the heading takes that quiet style, rows are 58 high, columns 16
  apart, a row with an `onTap` presses (one without leaves its cells their own
  taps), and a 1 px line parts them.
  `AppTable.plain` is the second measure, for a table of figures: the card
  padded 4, 16 at each side of a cell, rows 46 and the heading row 43 high.
  A fixed column may hold a `heading` widget in place of its label (a tick).
- **`StatusBanner`** ([status_banner.dart](status_banner.dart)) is a notice on a
  hand-cut sheet in one of three tones: calm (`pale`), attention (`wood`) or
  failed (`soft`, text in `onSoft`); `margin` (16 at the sides, 12 on top)
  is zero where the parent spaces it, as on the entrance sheet. **`NeedsYouBlock`**
  ([needs_you_block.dart](needs_you_block.dart)) is the «Precisa de você» block:
  a brush title, one sentence and the button that solves it, passed in as a
  widget and held to the block's width at 44 high; in dark the block is
  peach, so it lays the note palette over everything it holds: ink and
  button fill `noteInk`, cream on that fill, muted `#5A5A3E`, `card` the
  note's ground `noteGround`, `pale` the note's `notePale`, and the warm
  printed shadow `PrintedShadows.onNote` through `PrintedShadowsOverride`.
  The danger button there is the light one: `error` `#872F00` with a white
  `onError`. Content that reads those `AppColors` roles needs no colour of its
  own; `background`, `soft` and the rest stay dark-mode values; with no
  `action` the block is the title and the sentence alone. `children` stack
  under the title, each 12 apart, for a block that holds several entries.
- **Regression coverage** lives in
  [/test/shared/widgets](/test/shared/widgets), pumping each widget at the
  ceiling via [/test/support/text_scale.dart](/test/support/text_scale.dart)
  (`pumpAtTextScale` / `expectNoOverflow`) on a realistic phone viewport.

- **`LeavingRow` is a switch on a row, not an `AnimatedList`.** The caller keeps
  the row in the list it builds and flips `gone`; the row fades and slides
  (`fast`, `leave`), then its height closes (`base`, `enter`); `gone: false`
  opens the height, then fades the row in rising. The `gap` between rows lives
  inside the helper so it closes with the row. The row stays mounted at zero
  height while gone, so its child keeps its state through leave and return; it
  takes no taps, focus or semantics, and on the way back takes taps only once
  whole. Turning back mid-flight continues from the current frame. Under
  `context.motion` with less motion asked, gone and back are cuts in one frame.
  Caller contract: give every item's row a key (`ValueKey(item.id)`), or after a
  drop the next row inherits the collapsed state and plays the come-back; flip
  `gone` before any `await`, so the row leaves while the work runs; dropping the
  item from the list mid-leave snaps the row out: the list shortens in one frame.

- **`NameAndState`** ([name_and_state.dart](name_and_state.dart)) lays out a
  row's name and end state: the state shows whole on one line, the name gives
  way with an ellipsis, and only below 48 px of name does the state end in one.

- **`UpdatingLine`** ([updating_line.dart](updating_line.dart)) wraps a whole
  `Scaffold` and takes one switch, `checking`. A 3-high line is drawn over the
  content, below the status bar, only after the check lasted 250 ms (an
  animation clock, not a `Timer`): fades in on `enter`, out on `leave`, and a
  38% stroke runs across in 1100 ms (reversed under right-to-left). Screen
  readers hear `common_updating` once. With less motion asked, one still
  stroke fills the width.

- **`showAppSheet`** ([app_sheet.dart](app_sheet.dart)) is the one way a sheet
  opens: its own route. The frame (corner 26, grab) is the helper's; content
  leaves the top 24 free. The keyboard's insets are never read: content
  with a field pads itself. A `PopScope` that
  refuses the pop also holds against the swipe: the sheet springs back. `constraints`
  caps the sheet's width. It is always pushed on the root navigator, over the
  shell's bar, and leaves by itself when the address moves to another path,
  unless it was opened with `isDismissible: false`.
  Content asks `AppSheet.contains(context)` to know it sits on the phone sheet.
  From `AppShell.wideBreakpoint` the same call opens an **`AppWindow`**
  ([app_window.dart](app_window.dart)) in the middle through `showAppDialog`:
  520 wide, `card`, corner 24, padded 24/22/18, the question's lifted shadow, no
  grab; `constraints` is ignored. It keeps clear of the keyboard, takes the
  keyboard's insets from its content, and scrolls its content when taller than
  the room; content that scrolls by itself (a `DraggableScrollableSheet`) passes
  `scrollable: false`. Content asks `AppWindow.contains(context)` and drops its
  own padding there; inside it a `quietOnCard` button draws as `quiet` and an
  `onCard` disc as `resting` (card with the printed paper shadow).
  `showAppChoiceSheet` is the same pair for content that scrolls by itself and
  asks its own window width; `scrollable: true` makes that window scroll.
- **`showQuickNotice`** ([quick_notice.dart](quick_notice.dart)) says a short
  message on a hand-cut bar on the root `Overlay`, margin to margin. A new
  notice replaces a plain one on screen at once; one with an `action`, or asked
  `uncut`, is never cut short: newcomers wait (all of those, in order; of the
  plain ones only the latest) and show when it has left. A `key` makes a notice replace
  the showing or waiting one with the same key at once, and
  `quickNoticeOf(context).drop(key)` takes away the waiting one and the one on
  screen, at once. Plain over plain is
  immediate only when nothing waits: the line holds. Tones:
  calm and failed (`error`). It jumps in (`base`, `noticeJump`), leaves in
  `fast`; a live region. It stays long enough to be read, even under less
  motion: `noticeStay` up to `noticeShortLength` characters,
  `noticeStayPerCharacter` for each further one, at most `noticeStayMax`. An
  `action` (word and callback; `.undo` says «Desfazer») at its end keeps it at
  least `noticeStayAction` and runs once, on a tap. A downward swipe sends it away.
  `onGone` runs once it is off screen, whether it left or a new one replaced it.
  It stands 10 above the safe area, the keyboard and the bar of a visible
  `QuickNoticeFloor` (the shell's body), read live; from 1024 px it is a card up to 480 wide, centred past the `menuWidth` the floor reports; `quickNoticeOf(context)`
  takes a handle before an `await` to show one after the caller is gone;
  `quickNoticeOn(overlay)` takes one where only the overlay is at hand.

- **`AppOption`** ([app_option.dart](app_option.dart)) is one choice among
  several, with a title and an optional explanation: hand-cut, `card` at rest
  (`pale` with `onCard`), `primary` with the `check` sign at the end when
  chosen, and it takes the press of `Pressable`. `sign` puts a brush sign at
  18 before the words, in the title's colour. It paints its own
  printed shadow and puts a `PrintedShadowScope` around its content. The caller
  owns the selection and the gap between options; a screen reader hears each as
  one choice of a group, with title and explanation.
- **`AppLabelled`** ([app_labelled.dart](app_labelled.dart)) is a form group:
  its label (13/500, `secondary`) 8px over its piece (`gap` sets another).
  `spoken: false` leaves the piece's own words alone. A screen reader hears
  the label with the piece, not as a text of its own.
- **`AppTile`** ([app_tile.dart](app_tile.dart)) is the plain `card` surface.
  `outlined` draws a 2px `foreground` line inside it, around what was chosen.

- **`AppSelector`** ([app_selector.dart](app_selector.dart)) takes a null
  `selectedIndex` for a choice not made yet. It switches between up
  to three views of one list (asserted): a `tint` track, the chosen part
  hand-cut (`card`, `pale` in dark). Parts are equal while every label fits its
  share on one line; otherwise no part is narrower than its label at the chosen
  weight plus its padding, and the others share what is left, so choosing a view
  never moves a part. When no layout fits on one line, labels wrap rather than
  clip. A count is part of the label the caller passes. Each part not chosen
  takes the press of `Pressable`; the chosen one has nothing to do and does not
  press, but stays in the Tab order. Focus keeps the part's rounded corner. The
  choice changes at once, with no slide. `compact` draws the track 40 high
  instead of 48, for a selector that sits inline beside a label.

- **`AppField`** ([app_field.dart](app_field.dart)) is the one text field a screen
  may use. It wraps `TextFormField` and takes its whole look from the theme; it
  has no style of its own. `onCard` gives the on-a-card field; `lineHeight`
  opens up the lines of a long text.
  `enabled: false` switches it off. `helper` is one sentence under the box,
  flush with its start edge, in the secondary style; an error takes its place,
  one sentence at a time, same slot. `errorGap` lowers the error where a screen
  is drawn with more air above it.

- **`AppPickField`** ([app_pick_field.dart](app_pick_field.dart)) is the field
  one taps to pick: `AppField`'s look (`onCard` too), at least 48 high, the
  `value` at 17/500 or the `placeholder` in `secondary`, the `next` sign turned
  down at its end, and `sign` before the value when given. A button in
  semantics read as what it shows, or as `semanticLabel`; it takes the
  press of `Pressable`. The caller opens the picker. One line, cut with «…»;
  `wraps: true` lets a narrow field wrap its text instead (web import list).

- **`AppPasswordField`** ([app_password_field.dart](app_password_field.dart))
  is an `AppField` for a password: the lock (18) at the start, the text hidden,
  and an eye (18) plus the word Mostrar/Ocultar at the end that gives way to the
  typed text at large type. It takes `helper` as `AppField` does.

- `AppTick(sentence: true)` is a consent: the tick at the top of a sentence at
  15, line height 1.4. `AppTick(compact: true)` is a plain row: the label at 15
  on the row's centre, the whole row one control.

- **`AppTick` and `AppSwitch`** ([app_tick.dart](app_tick.dart),
  [app_switch.dart](app_switch.dart)) are the kit's hand-cut tick (26 square,
  `check` sign when marked; `pale` at rest with `onCard`) and switch (52 × 30, knob at the start edge off, the
  end edge on). Both keep their own size under any parent and take the keyboard.
  They paint the printed shadow unless switched off (`onChanged` null, then 40%)
  or inside a piece that paints one. The tick takes an optional `label` that is
  tappable and read once, or a `semanticLabel` read with no text shown; the knob and the label follow the reading direction.
  The state changes at once, with no slide; under the finger the switch shrinks
  as the buttons do. The filter sheet uses the switch; the
  theme's Material switch and tick take the kit's colours until each screen
  moves.

- **`AppChoice`** ([app_choice.dart](app_choice.dart)) is the kit's choose-one: a
  hand-drawn ring with a disc inside when chosen, no printed shadow, 26 square.
  It keeps that size under any parent and takes the keyboard. It takes an
  optional `label` that is tappable and read once; `onChosen` null switches it
  off (40%). The state changes at once, with no slide. `ProjectSwitcherSheet`
  and `LocalePickerSheet` use it.

- **`LocalePickerSheet`** ([locale_picker_sheet.dart](locale_picker_sheet.dart)) is «Idioma»: the eleven languages in `supportedLocales` order, each row an `AppChoice` and the language's own name (read in that language), 600 for the one in use; a tap sets the language and closes.

- **`ThemeModePickerSheet`** is «Aparência»: the device's, light or dark, built from `PickerTitle` and `PickerRow` (shared with `LocalePickerSheet`); a tap saves the choice on the device and closes.

- **`AppFilterChoice` and `AppActiveFilter`**
  ([app_filter_choice.dart](app_filter_choice.dart),
  [app_active_filter.dart](app_active_filter.dart)) are the two filter pieces.
  The choice sits in the filter sheet: hand-cut, 38 high in a touch area of 44,
  `card` at rest (`pale` with `onCard`) with the paper shadow, `primary` with
  the ink shadow when chosen. The active filter sits in the list: 36 high in 44, `primary`, no
  shadow, the name then a «close» sign; one tap on it calls `onRemove`, and a
  screen reader hears «Tirar o filtro {name}». The genre's subcategories use the
  choice, and so do the storytellers of «Filtrar» in a window. The
  theme's Material chips (`card`, no line, corners 12) and tabs (`primary` line
  of 2 under the chosen tab, a `border` line under the row) wear the same look
  until each screen moves.

- **`showAppQuestion`** ([app_question.dart](app_question.dart)) opens a question
  on its own route: a title, one line (`message`) or a caller's `body` such
  as a field, the caller's buttons (they pop the answer). A ground tap pops null unless `isDismissible` is false. It enters in
  `base` rising `rise`, leaves in `fast` in place, and scrolls if it overflows. **`showAppDialog`** gives the
  same ground and motion to a child the caller builds (an `AlertDialog`); every
  question opens through one of the two.
  **`showAppCrestedQuestion`** opens the same question with an `AppDisc` crest
  half over its top edge and its title and line centred, the caller's buttons
  stacked across its width.
- **`AppCover`** ([app_cover.dart](app_cover.dart)) covers the whole app on the page's ground, edge to edge: nothing under it takes a touch or reaches a screen reader. Its child sits in the middle, 32 from the sides inside the safe area, and scrolls if it overflows.

- **`ProgressBeads`** ([progress_beads.dart](progress_beads.dart)) shows an
  upload as ten hand-cut beads in a 140 × 10 strip, one every 14, whole beads
  only: `percent ~/ 10` are lit (`accent`), the rest `pale`; clamped to 0–10.
  Lit beads start at the leading edge, so at the right under right-to-left.
  A bead lights at once, with no animation. Decoration beside a word the
  caller writes («Enviando 42%»): left out of semantics.
- **`AppShareBar`** ([app_share_bar.dart](app_share_bar.dart)) splits its width by each part's value: 12 high, parts 3 apart with corners of 3, none under 6, a part at zero not drawn (all at zero: equal shares), in the colours the caller passes; out of semantics.
- **`ScreenFoot`** ([screen_foot.dart](screen_foot.dart)) is the band a screen's main buttons sit in at the bottom: the page's ground with a 1 px `border` line along its top and no shadow, 12 above, 16 at the sides, the device's bottom inset below (12 at least), `children` side by side 12 apart, one across the whole width. `shares` gives each its part of the width (`[5, 7]` is 1 : 1.4); equal when left out. The screen puts it under its scrolling page in a `Column` (the page `Expanded`), so the page's last part scrolls clear of it and, with the keyboard open, it rises above the keyboard. As a `Scaffold` bottom bar it would stay behind the keyboard: do not.
- **`PinnedFoot`** ([pinned_foot.dart](pinned_foot.dart)) wraps a screen whose `ScreenFoot` must be the only thing at the bottom. While the screen's tickers are on (it is the shown route of the shown tab) it registers with the shell's `PinnedFootHost`, and the shell hides its bottom bar; a screen behind another route or tab does not count. Outside the shell (the phone's pushed routes) it does nothing.
- **`TodoMark`** ([todo_mark.dart](todo_mark.dart)) is what is still to do: a
  dashed circle of 13 (stroke 1.5, no fill), 6 apart, then the caller's `label`
  at 13, weight 500, all in `foreground`; no fill and no outline around the
  word.
- **`ClayBar`** ([clay_bar.dart](clay_bar.dart)) is a still bar of clay where
  content will arrive: hand-cut, `clay` at 40%, `height` 14 by default, as wide
  as `width` or as the space it is given. It never animates. Left out of
  semantics: the screen labels a group of bars («Carregando»).
- **`StillRows`** ([still_rows.dart](still_rows.dart)) is the wait of a list:
  `count` rows (three by default, at most three) of `ClayBar`s 18 apart, each a
  44 × 44 shape, 14 of space, two bars 8 apart (14 and 10 high) at 62/40%,
  48/36% and 70/44% of the space left. Nothing moves. One image named
  `common_loading` («Carregando») for the group; the shapes are out of
  semantics. A screen that names the wait itself puts the rows inside its own
  `Semantics`. The leading shape sits at the right under right-to-left.

- **`ArriveSwap` and `Arrive`** ([arrive.dart](arrive.dart)) are how a list's
  first answer shows. `ArriveSwap(waiting, shapes)` keeps the `shapes` while
  `waiting`; when `waiting` turns false they fade out over `fast` on `leave`,
  then take no room. Under less motion, or when it never waited, they are gone
  in one frame. `Arrive(turn, child)` is one row: after `fast` plus `turn ×
  stagger` it fades in over `base` on `enter` while it rises `rise`, in its own
  `RepaintBoundary`, taking no tap until it begins. A null `turn` is whole on
  its first frame. The arrival plays once, when the row is built: the caller
  gives a `turn` only to the rows built in the frame the waiting ended, and
  null to every row built later (scrolled to, refreshed, new data). The row's
  tree keeps one shape before and after, so a tap across its end still lands.
  `afterShapes: false` drops the `fast` lead for a child that replaces no
  shape (a status band): it starts arriving on the frame it is built.

- **`AppButton`** ([app_button.dart](app_button.dart)) is the kit's pressable
  word, built on [hand_cut_button_style.dart](hand_cut_button_style.dart):
  `ink` (the main one) or `quiet`; `quietOnCard` when it stands on a card;
  `record` is the brick one and `menu` its size, both for the web menu. An
  optional `semanticLabel` is heard in the word's place; an
  optional `sign` leads the word, turned by `signTurns` (the `next` sign at 0.25
  points down). Off (`onPressed: null`) it takes the `tint`
  fill and no printed shadow; inside a `PrintedShadowScope` it paints none
  either. The focus tint shows only under keyboard navigation. Its height is
  its size's, on a desktop browser too (no compact density). `small` makes
  it 44 high; `danger` is the terracotta button, for inside the question that
  confirms and nowhere else.
- **`AppWordButton`** ([app_word_button.dart](app_word_button.dart)) is a
  word in `error` («Descartar») with no fill and no printed shadow. An optional
  `sign` sits before the word at 14, or `signSize`; `small` draws it 15 in a target 44 high.
  `padding` and `semanticLabel` replace its padding and what is spoken.
- **`AppLink`** ([app_link.dart](app_link.dart)) is an underlined word
  («Ver todas») with no fill. The underline sits flush with the word: Flutter
  has no offset for it, so the kit's 4px gap is not drawn. An optional `sign`
  sits before the word, inside the link and its 44 target, which desktop's
  compact density does not shrink. `flush` trims the
  side padding to `flushInset`, so the word lines up with text above it.
- **`AppSignButton`** ([app_sign_button.dart](app_sign_button.dart)) is a lone
  sign with no ring and a touch area of 44 by 44. `semanticLabel` names it for
  the screen reader, which can press it.
- **`BigChoice` and `BigChoiceRow`** ([big_choice.dart](big_choice.dart)) are the
  big choice of a person (`.person`: hand-cut disc of 56 with initials at 17,
  weight 600, or a `sign` at 18 when there are none, `plus` unless given) or a genre (`.genre`: hand-cut
  disc of 64 with its `sign` at 30). At rest the card colour on the paper
  shadow; on a phone sheet (`AppSheet.contains`) the `pale` tone on the paper
  shadow (a genre `onCard` too); in an `AppWindow` the `pale` tone with no shadow; chosen, `primary`
  with the mark in the card colour and the ink shadow, no ring. The name sits 8
  below at 13, weight 500 (600 chosen), centred, at the person's text size: it
  wraps between words on up to two lines, then «…»; a single word wider than its
  place breaks inside the word. A button in
  semantics, `selected` when chosen, and it takes the press of `Pressable`;
  `semanticLabel` replaces the name for the screen reader («Outro» is heard
  as «Escolher outra pessoa»). `BigChoiceRow` is four equal columns 10 apart,
  the empty ones left blank.
- **`StepDots`** ([step_dots.dart](step_dots.dart)): one dot per step, 8 × 8, 6
  apart; before `step` in `primary`, the `step` one 22 wide in `accent`, the rest
  in `border`. `semanticLabel` («Passo 3 de 5») is the caller's, localised.

Created and maintained by Nori.
