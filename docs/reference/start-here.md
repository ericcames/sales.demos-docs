# Start here

For anyone new who will be **working on** these demos, not only presenting them. You
do not need a Git or software background. This page tells you what to do and in what
order, and links to the detail.

**Only presenting?** Go to [Demos](../demos/README.md). There is nothing to install.

---

## The repositories

A repository, or "repo", is a shared folder that remembers every change.

| Repo | What it holds |
|---|---|
| [sales.demos](https://github.com/ericcames/sales.demos) | The automation that builds and runs the demos |
| [sales.demos-docs](https://github.com/ericcames/sales.demos-docs) | This site |
| [image.builder.pipeline](https://github.com/ericcames/image.builder.pipeline) | Builds the hardened RHEL and Windows images |
| [rego_policy_libraries](https://github.com/ynotbhatc/rego_policy_libraries) | The policy and compliance rules, maintained by @ynotbhatc |

```mermaid
flowchart LR
    I["image.builder.pipeline<br/><i>hardened images</i>"] --> S["<b>sales.demos</b><br/><i>the automation</i>"]
    R["rego_policy_libraries<br/><i>policy rules</i>"] --> S
    S --> E["Your RHDP environment<br/><i>AAP on OpenShift</i>"]
    D["sales.demos-docs<br/><i>this site</i>"] -. describes .-> S
```

---

## Your first day

1. **Get the code.** Follow
   [Getting started](https://github.com/ericcames/sales.demos#-getting-started) in the
   `sales.demos` README. It downloads the repos and starts Claude Code.
2. **Set up your laptop.** Type
   [`/sales-demos-first-time`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-first-time/SKILL.md).
   It checks what is missing and walks you through it. The written version is
   [First-time setup](first-time-setup.md).
3. **Order your own RHDP environment.** Everyone has their own, and nobody else's work
   touches it. [Which one to order](environments.md#where-sandbox-and-demo-come-from).
4. **Point the automation at it.** Follow the
   [New environment quick start](new-environment.md#quick-start), which uses
   [`/sales-demos-bootstrap`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-bootstrap/SKILL.md).
   Your cluster's details stay in a file on your laptop called `local.yml`, which is
   never shared. Allow about two hours, mostly unattended.
5. **Connect Claude to it.** Type
   [`/sales-demos-mcp`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-mcp/SKILL.md),
   so you can ask questions such as "is my cluster healthy?".

---

## How a change gets made

Claude does most of these steps for you. Knowing the order helps you follow along.

| Step | What it means |
|---|---|
| 1. **Issue** | Write down the problem before fixing it, on the repo's Issues page |
| 2. **Branch** | Make a private copy to work in, in its own folder (a "worktree"), so nobody trips over it |
| 3. **Pull request** | Propose the change, starting with `Closes #` and the issue number |
| 4. **Checks** | GitHub tests it automatically. All checks must be green |
| 5. **Merge** | The change joins `main`, the shared version everyone uses |
| 6. **Apply and prove** | For automation changes, update your AAP and run the change there |

A green check means the files are well formed. **It does not mean the automation
works.** Step 6 is what proves that, and
[`/sales-demos-dev-workflow`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-dev-workflow/SKILL.md)
takes you through it.

---

## Working with Claude Code

- **Start it in the `sales.demos` folder.** Its rules and its connections to your
  cluster load only from there.
- **Use the skills.** A skill is a tested procedure you run by typing `/` and its name.
  The [full list](https://github.com/ericcames/sales.demos#-skills) is in the README.
- **You can also ask in plain words.** "Build me a Windows server" finds the right skill.
- **More than one session can share your folder.** That is why changes are made in a
  separate worktree.

---

## The rules that matter most

1. **These repos are public. No customer information, ever.** Not in a file, a
   screenshot, an issue or a pull request.
2. **Passwords and keys live in one encrypted file on your laptop.** Never paste them
   anywhere else.
3. **Never add an `ansible.cfg` file to a repo.** It hides the one in your home folder
   and breaks downloads from Red Hat.

The reasons are in [Conventions rationale](conventions-rationale.md).

---

## Who reviews what

GitHub asks @ericcames, @mlowcher61 and @ynotbhatc to look at each pull request, but
**nothing waits for an approval**. Read changes after they merge, and open an issue if
something looks wrong.

---

## Where to go next

| You want to | Go to |
|---|---|
| Understand which cluster is which | [Environments](environments.md) |
| Find a file | [Repo layout](repo-layout.md) |
| Run something yourself | [Running playbooks](running-playbooks.md) |
| See what AAP can launch | [Running from AAP](running-from-aap.md) |
| Know why something was built that way | [Design Plans](../plan/README.md) |
