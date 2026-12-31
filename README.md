# Dialogue Tree Editor

A visual editor for branching dialogue in Godot 4. You build conversations as a graph of nodes, with flags, inventory checks, item trades and player choices. You can play them through in the editor, then save them straight to the Godot `.tres` resource your game loads, or to plain JSON.

It's a single HTML file that runs offline. There's nothing to install.

## Contents

- [Getting started](#getting-started)
- [Files and tabs](#files-and-tabs)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [How a conversation runs](#how-a-conversation-runs)
- [Editing nodes](#editing-nodes)
- [Flags and items (World tab)](#flags-and-items-world-tab)
- [Playtest](#playtest)
- [Using the trees in Godot](#using-the-trees-in-godot)
- [JSON format and schema](#json-format-and-schema)
- [Validation](#validation)
- [Troubleshooting](#troubleshooting)
- [Working on the editor itself](#working-on-the-editor-itself)
- [Credits](#credits)

## Getting started

1. Download `dialogue_tree_editor.html` and open it in **Chrome or Edge**.
2. Click **Open** (Ctrl+O) to open a `.tres` or `.json` tree, or **New** (Alt+N) to start one.
3. Edit, then press **Ctrl+S** to save.

Chrome and Edge can save straight back into the file you opened. Firefox and Safari can open files and edit them, but saving downloads a copy, because those browsers don't let web pages write to files.

To give the editor its own window, open it in Chrome and choose **⋮ → Cast, save, and share → Create shortcut**, then tick **Open as window**.

## Files and tabs

Each open tree gets a tab, and each tab keeps its own undo history, selected node and view.

- **Open** (Ctrl+O): open one or more `.tres` / `.json` files. You can also drag files onto the window. If a file is already open, the editor switches to its tab.
- **Save** (Ctrl+S): saves over the file the tab came from, in the same format. A tree that has never been saved asks where to put it; name it `.tres` or `.json` to choose the format.
- **Save As** (Ctrl+Shift+S): saves to a new file. The tab then points at the new file.
- **New** (Alt+N): opens a blank tree in a new tab.
- **Close**: the × on a tab, a middle-click, or Alt+W. If the tab has unsaved changes, the tab offers **Save & close**, **Discard** or **Cancel**.
- **Unsaved changes**: shown by an amber dot on the tab, an amber Save button, and a ● in the window title. The browser warns you if you try to close the page with unsaved work.
- **Export / Copy .tres and JSON**: download or copy the current tree without changing which file the tab is linked to.

**Godot uids are kept.** When you open a `.tres` that Godot has re-saved, the editor remembers the uids on the file and its scripts and writes them back on save. That way, scenes and resources that reference the tree by uid keep working.

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| Ctrl+S | Save |
| Ctrl+Shift+S | Save As |
| Ctrl+O | Open |
| Alt+N | New tree |
| Alt+W | Close tab |
| Ctrl+Z | Undo |
| Ctrl+Shift+Z or Ctrl+Y | Redo |
| Delete or Backspace | Delete the selected node (not while typing) |
| Mouse wheel | Zoom |
| Drag empty canvas | Pan |
| Drag a node | Move it |

Ctrl+N and Ctrl+W are taken by the browser, which is why new and close use Alt. Inside a text box, Ctrl+Z undoes your typing as usual. Outside one, it undoes edits to the tree. A whole burst of typing, or a whole node drag, counts as a single step.

## How a conversation runs

This is the same order the Godot `DialogueRunner` uses, and the editor's playtest follows it too:

1. **Enter a node.** Its on-entry effects happen: set flag, clear flag, then take items, then give items.
2. **Check its conditions**, top to bottom. The first condition whose requirements are met redirects to its target node, and that node is entered the same way. A condition with no requirements always passes.
3. **If no condition matched**, the node's line is shown.
4. **Then either:**
   - the player picks from the node's **choices** (any choice whose requirements aren't met is hidden). The picked choice's effects happen, then the conversation goes to its target, or ends if the target is empty.
   - or the node **auto-advances** to its next node, or ends if there is none.

A common pattern is a "router" start node with conditions such as *already has the key → thanks node*, *is waiting for payment and has the cash → trade node*, *has met before → hub*. The start node's own line is only shown on the very first meeting.

## Editing nodes

Select a node on the canvas to edit it in the **Node** tab of the sidebar. You can drag the sidebar's left edge to resize it; double-click the edge to reset it.

| Field | What it does |
| --- | --- |
| Node id | Unique, lower-case kebab-case (`greet-npc`). Renaming updates every link to the node. |
| Speaker / Portrait | Who's talking, and an optional portrait id. |
| Dialogue text | The line itself. |
| On entry: set / clear flag | Turns a flag on or off when the node is entered. |
| On entry: give / take items | Adds or removes items (with a count) when the node is entered. |
| Conditions | Redirects checked on entry. Each can require a flag, an item count, or both. |
| What happens next | Either **choices** or **auto-advance**. |

Each choice has its text, a target node, and optional requirements and effects:

- **Requirements:** only shown with a flag, and/or with at least N of an item.
- **Effects:** set flag, clear flag, give item, take item.
- **Quest ids** (starts / completes quest) are saved to JSON only. The Godot scripts don't read them.

**Trades.** Taking items never fails on its own: if the player is short, they simply lose what they have. Always put a requirement in front of a take, either a condition that requires the item (for a node) or a requirement on the choice itself.

Example: *"I'll take a map ($20)"* requires 20 cash, takes 20 cash and gives 1 map.

The **Start** badge marks the node a conversation begins at. Cards also show what each node does: flags set (`+flag`) or cleared (`-flag`), and items given (`+1 map`) or taken (`-20 cash`).

## Flags and items (World tab)

The **World** tab lists every flag and inventory item the tree uses, with a count of how many places use each one.

- **Add** new ones inline. Flags are kebab-case (`met-lenny`). Item ids allow lower-case letters, numbers, `-` and `_` (`security_key_2`), and must match the ids your game's `Inventory` uses exactly.
- **Rename** with a double-click or the pencil icon. Every reference in the tree is updated.
- **Remove** takes the entry off the list. Nodes that still use it keep working, and the toast lets you undo.
- **Godot script folder** is the `res://` folder that holds the `dialogue_*.gd` scripts, written into saved `.tres` files. The default is `res://entities/characters/npcs/dialogue_system/`. The setting is remembered in your browser.

Opening a file adds any flags or items its nodes use, even if they were missing from the list.

## Playtest

**Run Test** plays the tree from the start node in a pop-up window.

- Before or during a run, you can toggle flags in **Flags This Run**. **Use World Flags** turns on every flag in the World tab, and **Clear All** turns them all off.
- **Inventory This Run** shows the items given and taken so far, so trades and item checks behave as they would in the game.
- The run ends with **Conversation ended**, or with **Broken link** if it hits a target node that doesn't exist.
- **Restart** replays from the start with the current flags.

## Using the trees in Godot

The `.tres` files use these scripts, which live in the script folder set in the World tab:

| Script | Role |
| --- | --- |
| `dialogue_base.gd` | Shared requirements (`require_flags`, `forbid_flags`, `require_items`) and effects (`set_flags`, `clear_flags`, `give_items`, `take_items`). |
| `dialogue_tree.gd` | `start_ids` and `nodes`; `find()` and `find_start()`. |
| `dialogue_node.gd` | `id`, `redirects`, `lines`, `choices`, `next_id`. |
| `dialogue_line.gd` | `speaker`, `text`. |
| `dialogue_choice.gd` | `text`, `next_id`. |
| `dialogue_redirect.gd` | `next_id` (one per editor condition). |
| `dialogue_runner.gd` | Plays a tree: `start()`, `next_line()`, `choices()`, `choose()`, `continue_on()`. |
| `game_flags.gd` | The `Flags` autoload, server-authoritative and synced to clients. |

The scripts expect two autoloads:

- **`Flags`**, with `is_set(flag)` and `set_flag(flag, value)`.
- **`Inventory`**, with `has_item(id, amount)`, `add_item(id, amount)` and `remove_item(id, amount)`.

The scripts look both up by name at runtime instead of referring to them directly. This matters: if a base script fails to compile, Godot quietly drops its exported fields when it re-saves a `.tres`.

**Editing in Godot vs. the editor.** The editor reads its own copy of the tree from the `metadata/dialogue_editor` line of a `.tres`. Changes made in Godot's inspector aren't read back, and saving from the editor overwrites them. Make dialogue changes here.

**After moving the scripts**, change the script folder in the World tab, then re-save your trees so their paths update.

## JSON format and schema

JSON files are described by `dialogue-tree.schema.json` (JSON Schema draft-07). Point your editor at it for autocomplete and validation, or validate in CI with a tool such as `ajv`.

```json
{
  "id": "shopkeeper",
  "startNodeId": "greeting",
  "worldState": { "flags": ["bought-map"], "items": ["cash", "map"] },
  "nodes": {
    "greeting": {
      "speaker": "Shopkeeper",
      "portrait": "shopkeeper",
      "text": "Welcome. Looking for something?",
      "conditions": [{ "requiresFlag": "bought-map", "nextNodeId": "regular" }],
      "choices": [
        {
          "label": "I'll take a map. ($20)",
          "nextNodeId": "sold",
          "requiresItem": "cash",
          "requiresItemCount": 20,
          "takesItem": "cash",
          "takesItemCount": 20,
          "givesItem": "map",
          "givesItemCount": 1,
          "setsFlag": "bought-map"
        },
        { "label": "Just looking.", "nextNodeId": null }
      ],
      "editorMetadata": { "x": 150, "y": 200 }
    },
    "sold": { "speaker": "Shopkeeper", "text": "Pleasure doing business.", "autoNextNodeId": null },
    "regular": { "speaker": "Shopkeeper", "text": "Back again?", "autoNextNodeId": null }
  }
}
```

The main rules:

- **Ids:** node ids, the tree id and flags are kebab-case. Item ids may also use `_`.
- **What comes next:** a node has **either** `choices` **or** `autoNextNodeId`, or neither for a final line. It never has both.
- **Ending:** a `nextNodeId` / `autoNextNodeId` of `null` ends the conversation.
- **Counts:** `...Count` fields are whole numbers of at least 1 and default to 1. A count without its item is invalid.
- **Positions:** `editorMetadata` is for the editor's canvas only, and games can ignore it.

## Validation

The editor flags problems on the canvas:

- **Broken links**, where a choice, condition or auto-advance points at a node that doesn't exist. The card gets a red border and a warning icon.
- **Unreachable nodes**, where nothing leads to the node from the start node. These cards are dimmed with an amber ring. That's often intentional for a node only reached by a condition, but worth checking.

## Troubleshooting

**"This .tres has no editor data."** Only `.tres` files saved by this editor can be opened, because the editor needs its `metadata/dialogue_editor` line.

**Saving downloads a file instead of saving in place.** You're in a browser without file-system access (Firefox, Safari), or the file was dropped in from somewhere the browser won't let you write to. Use Chrome or Edge, and open the file with **Open** or by dragging it in.

**The browser asks for permission to edit a file.** That's Chrome checking that you're happy for the page to write to that file. Allow it once per session.

**An NPC always gives the same line in Godot.** Check the console for script errors in `dialogue_base.gd`, then look at the `.tres` in a text editor. If the `require_*` / `set_*` lines are missing, Godot dropped them while the script was broken; re-save the tree from the editor.

**A condition never fires.** Conditions are checked top to bottom, and the first match wins, so a broad condition above a specific one will hide it. Reorder them so the most specific comes first.

## Working on the editor itself

The editor's own code is the last `<script type="text/babel">` in the HTML file. It's plain React + JSX, compiled in the browser by the embedded Babel. Everything above it is bundled libraries (Tailwind, React, Babel and Font Awesome) so the file works offline. The code is laid out as:

- **Pure helpers**: JSON export, `.tres` export, opening files, requirement and effect checks. These don't touch React state.
- **`App`**: in order, editor state, node editing, flags and items, undo history, canvas, tabs and files, playtest, then the UI.

## Credits

Built on [dialogEditor](https://github.com/jyoung4242/dialogEditor) by jyoung4242. It was extended with Godot `.tres` export and import, clearing flags, inventory checks, item give and take, a World tab, undo/redo, tabs with save-in-place, and offline bundling.

Built with React, Tailwind CSS, Babel and Font Awesome.
