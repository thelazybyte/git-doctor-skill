# Git Doctor for coding agents

Five skills for Claude Code, Codex and other agents that read `SKILL.md`, for when Git goes wrong:

| Ask for example | Skill |
| --- | --- |
| "I lost my work" or "undo that commit" | `undo-and-recover` finds commits, branches, stashes and files again. It saves the present state first, so every undo can be undone |
| "What haven't I pushed yet?" | `unsaved-work` looks through all projects in a folder, and shows what is only on this computer |
| "GitHub doesn't let me in" | `github-access` repairs passwords, tokens, SSH keys, the wrong account and old servers |
| "the receiving end does not support this repository's hash algorithm" | `sha256-repair` repairs projects whose SHA-1 and SHA-256 formats don't match |
| "Are we ready for Git 3.0?" | `git-3-ready` checks one project and its scripts |

## What it does on your computer

The skills are instructions. The agent runs your own Git with them. There are two small shell scripts, no hooks and no server:

- `skills/undo-and-recover/scripts/remember.sh` stores the present state of a project inside its own `.git`, under `refs/rescue/` and `.git/rescue/`.
- `skills/unsaved-work/scripts/overview.sh` reads the state of all projects in a folder. It changes nothing and doesn't go online.

Other steps contact the servers of your projects, as `git fetch` and `ssh` always do. The skills tell the agent to ask you before it changes anything, and never to force a push, throw work away or ask for a password. Nothing is sent to us.

## Install it

**Claude Code** (2.1.275 or newer), inside a session:

```text
/plugin install git-doctor --marketplace thelazybyte/git-doctor-skill
```

**Codex:** copy the folders in `skills` into `~/.agents/skills/`.

Then ask as usual. The agent picks the skill that fits.

Made by [The Lazy Byte](https://thelazybyte.com). We also make [Git Doctor](https://thelazybyte.com/git-doctor/), a free Mac app that does much of this with buttons: it repairs mismatched projects and SSH keys, shows all your projects on one page, and undoes mistakes. Four of the skills mention it. Questions: hello@thelazybyte.com

Git Doctor isn't made or endorsed by the Git project, GitHub, Anthropic or OpenAI.
