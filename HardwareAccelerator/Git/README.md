# Git Folder (Version Control Notes)

This folder contains notes and instructions about version control for your project.

> NOTE: Your actual Git repository data is in the hidden `.git/` folder at the project root.
> This folder is for YOUR REFERENCE about how to use Git.

## What to add here:

| File | Description |
|------|-------------|
| `git_commands.md` | Quick reference of Git commands you used |
| `commit_history.txt` | A log of all your commits (run: `git log --oneline > commit_history.txt`) |
| `branching_strategy.md` | (Optional) Notes on how you organized branches |

## Why this folder exists:
Your thesis guide may ask: *"Did you use version control? Show me the commit history."*

Version control proves that YOU built the project step-by-step over time, 
not copied it from somewhere in one go. It is evidence of your work.

## Common Git commands for this project:

```bash
# Check status of your changes
git status

# Add all changed files
git add .

# Save a snapshot with a message
git commit -m "Completed Phase 2: LeNet-5 Training"

# View your commit history
git log --oneline

# Export commit history to a file
git log --oneline > Git/commit_history.txt
```

## When is it used?
- **Every time you finish a phase**: Commit your work.
- **Before thesis submission**: Export the commit log as proof of incremental work.
