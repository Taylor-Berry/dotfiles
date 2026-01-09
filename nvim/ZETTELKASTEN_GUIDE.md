# 🧠 Zettelkasten Guide for Neovim

Welcome to your elite note-taking system. This setup uses **Obsidian.nvim** to create a powerful, future-proof Zettelkasten using standard Markdown.

## 🌟 Philosophy

> "One thought, one note."

A Zettelkasten (Slip-box) is built on the idea of atomic notes linked together. Don't write a book in one file. Write small ideas and connect them to build a web of knowledge.

## ⌨️ Key Bindings

| Key | Action | Description |
| :--- | :--- | :--- |
| `<Space>zn` | **New Note** | Creates a new note with a unique ID. |
| `<Space>zd` | **Daily Note** | Opens today's daily journal entry. |
| `<Space>zf` | **Find Note** | Quick Switcher (Telescope) to jump to any note. |
| `<Space>zg` | **Grep Notes** | Search for text *inside* all notes (Live Grep). |
| `<Space>zt` | **Template** | Insert a template (e.g., for meetings/concepts). |
| `<Space>ch` | **Checkbox** | Toggle `- [ ]` checkboxes. |
| `gf` | **Go File** | Follow the link under your cursor. |
| `<Enter>` | **Smart Action** | Follow link OR toggle checkbox. |

## 📝 Note Structure

Your notes are standard Markdown files stored in `~/zettelkasten`.

### 1. Frontmatter (Metadata)
Every note should start with YAML frontmatter. This helps with organization and compatibility with apps like Obsidian.

```markdown
---
id: 1704289200-my-awesome-idea
aliases: [ "My Idea", "The Big Plan" ]
tags: [ #project, #idea ]
---
```

### 2. Linking (The Magic)
Connect your thoughts using **Wiki-links**.
-   Type `[[` and start typing the name of another note.
-   Select the note from the popup list to link it.
-   **Example**: `This concept relates to [[1704289200-other-note|Other Note]].`

### 3. Tags
Use hashtags to categorize loosely.
-   **Example**: `#learning`, `#nvim`, `#philosophy`
-   Place them in the frontmatter or anywhere in the text.

## 🚀 Workflow Example

1.  **Capture**: You have an idea. Press `<Space>zn`.
2.  **Title**: Enter a title (e.g., "Velocity in Agile").
3.  **Write**:
    ```markdown
    # Velocity in Agile

    Velocity is a metric for work completed...
    
    It relates to [[capacity-planning]] and [[sprint-goals]].
    
    #agile #scrum
    ```
4.  **Connect**: You later write about "Sprint Goals". When you type `[[Velocity`, your editor suggests "Velocity in Agile". Link it!

## 📂 Directory Structure

*   `~/zettelkasten/notes`: Your atomic notes.
*   `~/zettelkasten/dailies`: Your daily journals.
*   `~/zettelkasten/templates`: Markdown templates to speed up writing.
