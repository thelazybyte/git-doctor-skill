---
name: git-3-ready
description: "Checks one project for what breaks with Git 3.0, which plans SHA-256, a new way to store branches and the branch name main for new repositories. Use when somebody asks whether a project, its scripts or its build machines are ready for Git 3.0 or SHA-256, or what Git 3.0 changes."
license: MIT
---

# Is this project ready for Git 3.0?

Start with the good news: a project that exists stays as it is and keeps working. Git has no plan to drop SHA-1, and there is no release date for Git 3.0 yet (https://git-scm.com/docs/BreakingChanges). What can break are new repositories, scripts and build machines. Don't make it sound worse than it is.

## 1. Look, change nothing

```sh
git --version
git rev-parse --show-object-format
git grep -nIE "git( -C [^ ]+)? init" -- . ":!*.md"
git grep -nIE "\.git/(HEAD|refs|packed-refs)" -- . ":!*.md"
git grep -nIE "git (whatchanged|pack-redundant)|name-rev .*--stdin" -- . ":!*.md"
git grep -nIE "actions/checkout@" -- .github
git grep -nIE "\{40\}" -- . ":!*.md" ":!*.lock"
cat .gitmodules
```

Read every line that they find. Most are harmless. Only name those that you can explain.

## 2. Sort what you found

**Breaks when Git 3.0 comes:**
- `git init` followed by `git fetch` or `git push` with a server that is SHA-1. The new repository is SHA-256, and Git refuses. Use `git clone`, or `git init --object-format=sha1`.
- `git init` and then the branch `master`. The new name is `main`. Use `git init -b master`.
- Reading `.git/HEAD`, `.git/refs` or `.git/packed-refs`. A fresh clone doesn't have the branches there anymore. Use `git symbolic-ref --short HEAD`, `git rev-parse HEAD` or `git for-each-ref`.
- `git whatchanged`, `git pack-redundant` and `git name-rev --stdin` are gone. Use `git log --raw`, nothing, and `git name-rev --annotate-stdin`.
- `actions/checkout` on build machines with Git 3.0, for SHA-1 projects (https://github.com/actions/checkout/issues/2631). `GIT_DEFAULT_HASH: sha1` under `env:` helps. GitHub's own machines don't have Git 3.0 yet.

**Only matters if this project moves to SHA-256:** patterns for 40 characters, database columns with 40 characters, `actions/checkout` before 6.0.3, submodules that stay on SHA-1.

**Other people:** Git before 2.45 can't open a repository that Git 3.0 made with its new way to store branches.

## 3. Prove it instead of guessing

A script can be tried today, with a copy of the project and a repository made for the test:

```sh
GIT_DEFAULT_HASH=sha256 GIT_DEFAULT_REF_FORMAT=reftable bash THE-SCRIPT
```

It acts like Git 3.0 for new repositories. The second setting needs Git 2.45 or newer, and older versions ignore it. The first branch still gets its old name. Read the script first, and don't run anything that publishes, deletes or deploys.

## 4. Tell the person

One sentence first: "Your project keeps working. 2 lines need a change before Git 3.0." Then each line with file, number and the new text. Offer to change them. If they aren't ready, `git config --global init.defaultObjectFormat sha1` keeps new repositories on SHA-1.

What broke in our tests with a build of Git that has the 3.0 changes on: https://thelazybyte.com/blog/git-3-sha-256/
