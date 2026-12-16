local M = {}

-- Each row has a searchable title, the keys to try, and a read-only walkthrough.
local topics = {
  { "Start here: your first edit", "i  Esc  Ctrl+S", [[
1. Click inside a file. Press Esc to get to Normal mode.
2. Press i to enter Insert mode. Type a few words.
3. Press Esc, then Ctrl+S to save. Press u to undo an edit.
Try searching this guide for: make file, folder, copy, switch or quit.]] },
  { "Read shortcuts: lowercase and capital letters", "v vs V", [[
v means tap v. V means hold Shift and tap v. They do different things!
yy means tap y twice. Ctrl+h means hold Ctrl while tapping h.
Space e means tap Space, release, then tap e. Space is the leader key.
For :w, type the colon, then w, then press Enter.]] },
  { "Modes: stuck typing or can't type?", "Esc  i  v  :", [[
In the editor, Esc returns to Normal mode: letters now run commands.
i starts typing. v selects characters. V (Shift+v) selects whole lines.
: starts a command. Enter runs it; Esc cancels it.
If you're in chat or Explorer, click the code first, then press Esc.]] },
  { "Explorer: open files and browse folders", "Space e", [[
1. From the editor press Esc, then Space, then e to toggle Explorer.
2. Use the arrows or j/k to move down/up. Enter opens a folder or file.
3. h folds a folder. Backspace shows the parent directory.
Press ? for Explorer shortcuts. Press q in the tree to close it.]] },
  { "Make a new file in Explorer", "Space e  →  a", [[
1. Press Esc, then Space e. Highlight the folder where the file belongs.
2. Press lowercase a in the file tree. Type notes.txt and press Enter.
3. Press Enter on the new file to open it. Press i to type.
4. Press Esc, then Ctrl+S to save.]] },
  { "Make a new folder / directory", "a  →  notes/", [[
1. Press Esc, then Space e. Highlight the parent folder in Explorer.
2. Press a, type notes/ and press Enter. The last slash makes a folder.
3. Highlight notes and press a again to add something inside it.
Without the final slash, Explorer creates a file called notes.]] },
  { "Create nested folders and a file together", "a  →  src/app/main.cpp", [[
In Explorer (Space e), highlight the folder you want to start in.
Press a, type src/app/main.cpp and press Enter.
Explorer makes any missing folders and creates main.cpp inside app.
To create only the folders, enter src/app/ instead.]] },
  { "Rename a file or folder", "Explorer: r", [[
In the Explorer tree, highlight the item and press lowercase r.
Edit the name in the prompt. Check the extension, then press Enter.
Esc cancels. To rename a variable in code instead, use Space c r.]] },
  { "Move files to another directory", "Explorer: Tab  →  m", [[
In Explorer, highlight a file and press Tab to mark it. Repeat as needed.
Move the cursor to the destination folder, then press lowercase m.
Check the destination before confirming. Tab toggles a mark off too.]] },
  { "Copy or duplicate a file", "Explorer: c  or  y  p", [[
To duplicate: highlight one file, press c, type a new name and hit Enter.
To copy elsewhere: press y on the file, highlight another folder, press p.
In Explorer, y copies a path. In the editor, y copies selected text.]] },
  { "Delete a file or folder", "Explorer: d", [[
Highlight the item in Explorer and press d. Read the confirmation first.
Check for marked items: deletion can affect several files at once.
Deleting a folder removes its contents. Editor undo won't restore files.
To just close a file, use Space b d from the editor instead.]] },
  { "Show hidden files, refresh or search Explorer", "H  I  u  /", [[
In the tree, Shift+h toggles hidden files such as .env.
Shift+i toggles ignored files. Lowercase u refreshes the tree.
Press / to focus search. Type a name and press Enter to reveal a result.]] },
  { "Switch panels: Explorer, code and OpenCode", "Ctrl+h / Ctrl+l", [[
Typical layout:  Explorer  |  Code editor  |  OpenCode
Ctrl+h moves one panel left. Ctrl+l (lowercase L) moves one panel right.
From chat, Ctrl+h returns to code. From code, Ctrl+h goes to Explorer.
You can also click any panel. F4 shows or hides chat.]] },
  { "Switch open files / buffers", "Space ,", [[
A buffer is Neovim's working copy of a file. A window displays a buffer.
Press Esc, tap Space, then comma. Search and press Enter to switch.
Shift+h and Shift+l cycle through buffers from the code editor.
Space b d closes the current buffer without deleting the file on disk.]] },
  { "Zoom text / change font size in Kitty", "Ctrl+Shift+=  /  Ctrl+Shift+-", [[
Hold Ctrl+Shift and tap = to zoom in or - to zoom out.
Explorer, code and OpenCode share one font size in terminal Neovim.
Ctrl+Shift+Backspace resets Kitty's font size.]] },
  { "Split windows and move between them", "Ctrl+w  v  or  s", [[
In Normal mode hold Ctrl and tap w, release both, then tap v for side by side.
Use Ctrl+w then s for a split above/below. Ctrl+P opens a file in it.
In the editor Ctrl+h/j/k/l moves left/down/up/right. :q closes one window.]] },
  { "Copy and paste selected text", "v  →  y  →  p", [[
1. Press Esc. Put the cursor on the first character, then press v.
2. Use the arrows to highlight text. Press y to copy (Vim calls it yank).
3. Move to the destination. Press p to paste after the cursor, P before.
You can also drag over text with the mouse, then press y.]] },
  { "Copy lines or select all", "yy  3yy  ggVGy", [[
In Normal mode, yy copies one line. 3yy copies three starting here.
Or press Shift+v, select lines with the arrows, then press y.
For the entire file, tap g twice, Shift+v, Shift+g, then y.
For copied lines, p pastes below the current line and P pastes above.]] },
  { "Clipboard: copy between Kitty, Windows and chat", "Ctrl+Shift+C / V", [[
In Kitty, hold Shift and drag over terminal text, then press Ctrl+Shift+C.
Click OpenCode's input or press i in the editor, then press Ctrl+Shift+V.
For Vim's system clipboard, select text with v and type "+y to copy.
In Normal mode type "+p to paste. This uses WSL's clipboard provider.]] },
  { "Cut, delete and replace text", "dd  d  x  c", [[
Esc then dd cuts a line. Use p to put it below another line.
x deletes a character. Select with v, then press d to cut the selection.
Press c on a selection to replace it, type new text and press Esc.]] },
  { "Undo and redo edits", "u  /  Ctrl+r", [[
Press Esc then lowercase u to undo. Repeat to go further back.
Hold Ctrl and tap r to redo. Shift+u restores changes to a line instead.
Ctrl+S saves the version you're looking at.]] },
  { "Insert text or add a new line", "i I  a A  o O", [[
In Normal mode i types before the cursor, a after it.
I starts at the first non-blank character, A at the end of the line.
o opens a line below. O (Shift+o) opens a line above.
All six start Insert mode. Press Esc when finished.]] },
  { "Move the cursor or jump to a line", "gg  G  :42", [[
Use the arrows or h/j/k/l for left/down/up/right in Normal mode.
w moves to the next word, b goes back. 0 goes to line start, $ to end.
gg jumps to the top, G to the bottom. Type :42 and Enter to go to line 42.]] },
  { "View images and PDFs: JPEG, PNG, WebP and more", "Ctrl+P  →  Enter", [[
Find a file with Ctrl+P or in Explorer and press Enter to preview it in Kitty.
In a PDF, press j or Right for the next page, k or Left to go back.
PageDown and PageUp work too. Type 5j to skip forward five pages.
Press Space b d to close the preview without deleting the file.]] },
  { "Find a file by name", "Ctrl+P", [[
In the code editor press Ctrl+P. Type part of a file name.
Use Up/Down to choose a result. Enter opens it; Esc cancels.
For files you've already opened, tap Space then comma in Normal mode.]] },
  { "Search text in this file or project", "/  or  Space /", [[
In Normal mode press /, type text and press Enter to find it in this file.
n goes to the next match and Shift+n goes back. Esc clears highlights.
Space then / searches the project. Choose a result and press Enter.]] },
  { "Save, save as or save all files", "Ctrl+S  :w  :wa", [[
In the editor use Ctrl+S, or press Esc and type :w then Enter.
For an unnamed file type :w notes.txt and press Enter.
:saveas draft.txt switches to a new copy. :wa saves all changed files.
Type :pwd and Enter to see where relative paths start.]] },
  { "Quit, exit or close without saving", ":q  :wq  :confirm qall", [[
Press Esc, type the command including the colon, then press Enter.
:q closes this window. :wq saves and closes it.
:confirm qall quits the editor and asks about unsaved changes.
:q! closes without saving; you can lose edits.]] },
  { "OpenCode: show chat and return to code", "F4", [[
F4 toggles the right-hand chat. It starts with opencode . --auto.
This approves permissions unless explicitly denied. Use trusted projects.
Ctrl+h moves left to the code. Ctrl+l moves right to chat.
If chat has focus but won't take text, press i to enter terminal input.]] },
  { "OpenCode: ask about selected code", "Space a a", [[
Save first with Ctrl+S so OpenCode can read the latest file.
Press Esc, Shift+v and use arrows to highlight lines. Tap Space, a, a.
Chat adds the file and line range. Type 'Why does this loop stop?'
Press Enter to send. Without a selection, chat uses the current line.]] },
  { "OpenCode: explain, fix, review or test", "Space a s", [[
Save your code. Optionally select lines using Shift+v and the arrows.
Tap Space, a, s to browse OpenCode actions. Choose a prompt with Enter.
Review the draft in chat. Press Enter there to send it.]] },
  { "Format code, rename a symbol or fix errors", "Space c f / r / a", [[
In Normal mode tap Space, c, f to format. Space c r renames a symbol.
Space c a lists code actions at the cursor. K shows documentation.
These features depend on language tools being available for the file.]] },
  { "Open a project or run terminal commands", "nvim .  /  Ctrl+/", [[
In WSL, run cd ~/my-project (use your folder), then run nvim .
The dot means the current directory. Quote paths with spaces.
In the editor use Ctrl+/ or search 'Open terminal' in Ctrl+.
At a shell prompt, pwd shows the current folder and ls lists its contents.]] },
  { "Discover shortcuts and practice Vim", "Space  :Tutor", [[
Press Esc, then Space and pause. A menu shows the next possible keys.
Ctrl+. searches commands. Press . again for this guide. F1 also works.
Type :Tutor then Enter in Normal mode for a hands-on lesson.
Try :help yank for built-in help on copying. Use :q to close help.]] },
}

function M.open()
  local items = {}
  for _, topic in ipairs(topics) do
    local title, keys, steps = unpack(topic)
    items[#items + 1] = {
      text = title .. "    " .. keys,
      preview = { text = keys .. "\n\n" .. steps, loc = false },
    }
  end
  Snacks.picker({
    title = "Beginner guide • Type to search • ↑↓ to browse • Esc to close",
    items = items,
    format = "text",
    layout = { preset = "vertical", layout = { width = 0.85, max_width = 100 } },
    preview = "preview",
    win = { preview = { wo = { wrap = true, linebreak = true } } },
    confirm = "close",
  })
end

return M
