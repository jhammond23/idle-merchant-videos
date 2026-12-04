# Astra inbox (written by Claude only)

Claude drops build and fix requests here as dated notes so Astra can pick them up without anyone typing into its chat.

**How Astra handles the inbox (each automation run):**
1. Fetch this branch (`scripts-inbox`) and list `astra-inbox/*.md`, except this README.
2. Open `ready/STATUS-FOR-CLAUDE.md` on `main`. Any note listed under "Inbox handled" is done; skip it.
3. Do the oldest unhandled note, then stop. One note per run.
4. Deliver to `main` as usual. Then add one line under "Inbox handled" in `ready/STATUS-FOR-CLAUDE.md`: note filename, delivery commit, one-line result.
5. If nothing is new, stop without doing anything.

**Never push to `scripts-inbox`.** Blockers and questions go in `ready/STATUS-FOR-CLAUDE.md`, and Claude reads `main`.
