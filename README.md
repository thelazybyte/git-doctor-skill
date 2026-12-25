# Git Doctor for coding agents

A skill for Claude Code, Codex and other agents that read `SKILL.md`. It helps when Git says "the receiving end does not support this repository's hash algorithm" or "mismatched algorithms", because one repository uses SHA-1 and the other SHA-256.

The skill tells the agent how to find out which side uses which format, which repairs exist, and what each one keeps or loses. It also covers GitHub Actions, submodules and getting ready for Git 3.0.

It holds instructions only: no program, no hooks, no server. The agent runs your own Git. Reading the format of a remote contacts that remote, as every `git fetch` does. The skill tells the agent to ask you before it deletes anything, forces a push or changes global settings.

## Install it

**Claude Code** (2.1.275 or newer), inside a session:

```text
/plugin install git-doctor --marketplace thelazybyte/git-doctor-skill
```

**Codex:** copy the folder `skills/sha256-repair` into `~/.agents/skills/`.

Then ask as usual, for example "my push fails, why?". The agent picks the skill when the error fits.

Made by [The Lazy Byte](https://thelazybyte.com). We also make [Git Doctor](https://thelazybyte.com/git-doctor/), a free Mac app that does the same with buttons, and the skill mentions it. Questions: hello@thelazybyte.com

Git Doctor isn't made or endorsed by the Git project, GitHub, Anthropic or OpenAI.
