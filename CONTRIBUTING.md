# Contributing

This repo holds the **words** for the demos — talk tracks, run sheets,
architecture guides, objections. The automation they describe lives in
[sales.demos](https://github.com/ericcames/sales.demos). Read
[`docs/demos/README.md`](docs/demos/README.md) before writing: it has the rules
these documents follow and why there are two layers rather than one.

## Three-tier documentation split

| Tier | Home | Content |
|------|------|---------|
| Automation | [sales.demos](https://github.com/ericcames/sales.demos) | Playbooks, inventory, skills, terraform |
| Demo docs | **This repo** | Talk tracks, run sheets, architecture, objections |
| Image factory docs | **This repo**, `docs/image-factory/` | Where the hardened images come from, and the evidence behind them |
| Marketing | [Google Drive](https://drive.google.com/drive/folders/1Me_blEFV-xHUyZeL48F0GjCyWl3_KSxG) | Key messages, Gemini prompts, product links |

New documentation goes here or to Google Drive, **not** to `sales.demos`.

## Never commit

- Customer or company names — in any file, commit message, PR title or body, or
  issue. Not in a talk track, not in an example, not in a screenshot.
- Credentials of any kind: bearer tokens, private keys, AWS keys, GitHub tokens.

**RHDP URLs are the documented exception.** `*.dyn.redhatworkshops.io`
hostnames and cluster IDs are ephemeral demo-platform addresses, not
customer-identifying, and appear in run sheets on purpose. Do not "fix" them
into placeholders. See [`.github/SECURITY.md`](.github/SECURITY.md).

## Preview before you push

`mkdocs serve`, then click the URL it prints. See
[Getting started](README.md#-getting-started) in the README for the one-time
install and why the address only answers while the server is running — that is
the single copy of these instructions.

## Adding a demo

1. `cp -r docs/demos/_template docs/demos/<slug>`
2. **Write `run-sheet.md` first.** It forces the arc into a shape that fits the
   slot; everything else is easier afterwards.
3. Fill in the other four standard files — `README.md`, `talk-track.md`,
   `architecture.md`, `objections.md`.
4. Add the nav entry in [`mkdocs.yml`](mkdocs.yml) **and** a row to the table in
   [`docs/demos/README.md`](docs/demos/README.md). A page with neither is built
   and unreachable.
5. End the talk track with the source table mapping each claim to the file in
   `sales.demos` that backs it. **If you cannot source a sentence, cut it.**

A sixth file needs a reason — `docs/demos/README.md` explains the one that has
earned it so far.

## Workflow

1. **Open an issue before writing.** Label it — run
   `gh label list --repo ericcames/sales.demos-docs` and apply every label that
   fits. This repo has an `accessibility` label the sibling repos lack; use it
   when a change is about a barrier rather than a bug.
2. **Branch from `main`; never commit to it directly.** Name the branch
   `<type>-<issue>-<slug>` — `docs-2-edge-sno-guide`. Carrying the issue number
   links the branch back to the decision without anyone reading `git log`.
3. **One concern per PR.** Group by shared root cause, not item count. The test:
   would you revert these together? Then ship them together.
4. Run `mkdocs build --strict` — it must be clean.
5. **Check every link you added.** CI checks internal links only; external
   URLs must return 200, and nothing but you checks that. This has bitten before. Run
   [`/docs-check`](.claude/skills/docs-check/SKILL.md) rather than doing it by
   hand — it checks both, plus the strict build and the `- #N` heading trap, in
   about 30 seconds.
6. Open a PR with `Closes #N` in the body, so the issue closes on merge.

**There is no changelog to update.** The per-PR obligation was retired on
2026-09-10 (#18) — it had never had a release to anchor it, and every PR touched
it. What changed lives in `git log` and the closed issue; the accumulated history
is archived at [`docs/reference/history/`](docs/reference/history/README.md).

**`main` is protected**, and it applies to admins. A pull request is always
required, with **0 required approvals** — zero is deliberate, not laziness: a PR
should not block on a second person being around. Zero still forces the
branch-and-PR flow, which is the part that matters.

This used to be justified by "there is one collaborator", and that stopped being
true (#20). @mlowcher61 co-owns every path in `.github/CODEOWNERS`, so an
approval requirement is now possible where it once would have deadlocked — it is
still not wanted, for the reason above. CODEOWNERS **requests** review here and
does not gate: `require_code_owner_reviews` is `false`. The three required CI checks below must pass, and PR
conversations must be resolved.

## CI checks

Three required checks on every PR ([`.github/workflows/lint.yml`](.github/workflows/lint.yml)):

| Check | What it does |
|---|---|
| `mkdocs-build` | Runs `mkdocs build --strict`. Catches a broken nav entry, bad YAML, a missing page, or any build warning. |
| `link-check` | [`utilities/check-links.py`](utilities/check-links.py) — every internal link must resolve on the built site. External URLs are not checked. |
| `secret-guard` | [`utilities/check-no-secrets.sh`](utilities/check-no-secrets.sh) — scans tracked files for bearer tokens, private keys, AWS access keys and GitHub tokens. |

A fourth job, `zensical-trial`, is **not** required. It builds the same source
with Zensical, the planned replacement for MkDocs (#231), and keeps the built
site as a download on the run. If it fails on your PR, say so on #231.

The site deploys to GitHub Pages on push to `main`
([`.github/workflows/pages.yml`](.github/workflows/pages.yml)). The same
run adds a Zensical preview at `/zensical/` (#231). **Nothing else
deploys from CI**, and no check reads prose — a green run means the site
compiled, its internal links resolve, and no credential is tracked. It says nothing about whether a claim is
true. That is what the source table at the end of each talk track is for.

## Worktrees

**This working tree may be shared by more than one Claude Code session at a
time**, and the branch can change under you. Always use an isolated worktree for
changes; treat the main checkout as read-only.

```bash
git worktree add ../sales.demos-docs-<slug> -b <branch-name>
cd ../sales.demos-docs-<slug>
# ... work ...
git worktree remove ../sales.demos-docs-<slug>
```

Re-check `git branch --show-current` immediately **before** `git add` and
`git commit`, not once at the start of the task.

## After merge

Merged branches delete themselves on the remote — `delete_branch_on_merge` is
enabled. The local copy survives:

```bash
git checkout main && git pull && git branch -d <branch>
```

Use `-d`, never `-D`. After a **squash** merge `-d` prints a warning that the
branch is "not yet merged to HEAD" — that is expected and means nothing, because
a squash puts a new commit on `main` and the branch tip never becomes an
ancestor of it. Confirm with `gh pr view <n>` if unsure.
