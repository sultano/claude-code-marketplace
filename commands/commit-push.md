---
description: Create a commit with specific changes and push to remote
---

The user may provide instructions about what to commit and how. Follow their guidance carefully.

Follow these steps to commit and push changes:

1. Run `git status` and `git diff` (both staged and unstaged) in parallel to see all changes
2. Run `git log -5 --oneline` to understand the commit message style
3. If the user provided specific instructions:
   - Only stage and commit the files/changes they specified
   - Use their guidance for the commit message if provided
   - Ask for clarification if their instructions are ambiguous
4. If no specific instructions were given:
   - Stage all relevant untracked and modified files
   - Create a concise, descriptive commit message automatically
5. Analyze the changes and create/refine the commit message:
   - Follow the existing commit message style from git log
   - Focus on the "why" rather than the "what"
   - Keep it 1-2 sentences maximum
6. Stage the appropriate files (based on user instructions or all changes)
7. Create the commit with the message
8. Push to the remote repository
9. Confirm success with final `git status`

IMPORTANT: Never include Claude signatures or "Generated with Claude Code" in commit messages.
