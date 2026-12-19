# dMouseOverCasts changelog

## 2.2.0

- **Settings in the shared settings window.** `/dmo` opens dMouseOverCasts'
  page in the settings window Danpiel's addons share (`/daddons`), in EllesmereUI's colours, square
  switches and all. It is the default look; EllesmereUI's panel is used only if you pick it with
  `/dmo style ellesmere` (`/dmo style flat` goes back). In combat, where neither opens, `/dmo` shows
  the addon's own window. The page in the game's AddOns settings and the "Blizzard" look are gone.

The `.toc` lists a new file, `LibDanpielUI.lua`: restart the game after updating, `/reload` is not enough.

## 2.1.1

- **A spell for Shift, Ctrl or Alt that is not cast.** The game looks for a binding of the whole combination before the plain key, and many are taken out of the box: Ctrl+1…0 are pet buttons, Shift+1…6 action bar pages, Ctrl+F1…F10 stances and forms. With the macro on such a key the combination never reaches it. The addon now checks the keys of the bar buttons its macros are on: it says in chat once which combination runs what, shows it in red under the macro text and in `/dmo list`, and the new button **Free the keys** unbinds it after a confirmation (out of combat). You can bind it again in the game's key bindings.

No new files: `/reload` after updating is enough.

## 2.1.0

**Builder**

- **Shift, Ctrl and Alt variants of the helpful spell.** The rows "+ Shift", "+ Ctrl" and "+ Alt" take another spell or another rank, cast instead of the regular one while the key is held, at the same units. The action button shows the variant of the key you hold.
- **Ranks** (WoW Forever). A spell your spellbook has several ranks of gets a menu: the highest rank (the macro holds the bare name and follows you as you learn new ranks) or a fixed one (`Lesser Heal(Rank 2)`).
- **Partial macros.** One spell is enough: only a helpful one or only a harmful one. "Cast on the target" and "on yourself" are separate checkboxes.
- **Long macros.** A macro with both spells and the target fallback can be written in two ways; the addon takes the one that fits into the 255 bytes of a game macro. Macros without variants keep the text of 2.0.0.

**Settings**

- **Three looks, switched without a UI reload** with "Settings look" under the macro list or `/dmo style ellesmere | flat | blizzard`:
  - **EllesmereUI**: a dMouseOverCasts section inside EllesmereUI's settings panel. The default when EllesmereUI is installed.
  - **Flat**: the addon's own window in the same flat dark look. The default without EllesmereUI.
  - **Blizzard**: the page in the game's options, stock controls.
- The spell list under a box keeps your pick when the client takes the keyboard from the box on the mouse press.

The `.toc` gained files: restart the game after updating, `/reload` is not enough. The addon says so in chat instead of failing.

## 2.0.0

First public release, for **WoW: Forever** (Interface 16001) and retail **Midnight** (12.1).

- Pick a helpful spell for friends and a harmful one for enemies: the addon writes a regular game macro that casts on the unit under the mouse, in the world, on a nameplate or on a unit frame. Drag the macro to an action bar; keys and bindings are not touched.
- Spells are picked from your spellbook: type a name, browse the book, drag a spell or shift-click it.
- Options per macro: name, character or general macros, cast on the target when nobody suitable is under the mouse, the helpful spell on yourself otherwise, skip dead units, edit the macro by hand.
- The button shows the spell that would be cast right now.
