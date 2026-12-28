# Talk track: Identity with IdM and Active Directory

**Rehearse from this. Present from [`run-sheet.md`](run-sheet.md).**

---

## Who is in the room

**You are the pre-sales engineer.** Every document in this folder is written to
you.

**They run Linux servers in a company whose people live in Active Directory.**
Someone from identity may be there to protect AD, and someone from audit to ask
for a list.

| They do not care about | They care intensely about |
|---|---|
| Kerberos | Who still has access and should not |
| Another directory to run | Not creating people twice |
| Ansible syntax | Showing an auditor the rule, not a spreadsheet |

Two delivery notes:

- **Never say it replaces AD.** It doesn't, and the AD owner will stop listening.
- **Do not explain Kerberos.** If someone asks, the
  [architecture page](architecture.md) has the picture.

---

## Beat 1 · What one person may do (0–3)

> **"This is a web operator. They can restart the web service. They can't read the
> password file. That's not a setting on this server. It's a rule in one place,
> and every web server follows it."**

**Why this beat exists.** Central sudo is the part most teams do by hand, server
by server. Start with the thing they recognise.

**Transition:** *"So what happens when somebody new starts?"*

---

## Beat 2 · The new hire (3–8)

> **"Name, state, group. Notice what's not in that list: there's no
> administrators. This form can't make one, whoever fills it in."**

When they are refused:

> **"I didn't touch the server. I didn't look up which servers. The account's
> disabled in one place, and the server asked."**

**Why this beat exists.** Granting access is easy. Taking it away is what fails
audits.

**Transition:** *"But your people aren't in here. They're in Active Directory."*

---

## Beat 3 · Someone from Active Directory (8–12)

> **"This person has never existed in our directory. They signed in with their
> Windows password. Active Directory says they're a domain admin, and our rule
> says what a domain admin gets on Linux."**

After the refusal:

> **"And being in Active Directory isn't enough. You need to be in a group that
> somebody mapped, on purpose."**

**Why this beat exists.** It answers "do we have to recreate everyone?" before it
is asked. Nobody was copied.

**Transition:** *"Servers are one half. The other is the tool that changes them."*

---

## Beat 4 · The same people in AAP (12–15)

> **"The auditor signs in with the same account. They see everything, and
> every launch button is grey. If they change teams, somebody moves their group,
> and it's different the next time they sign in."**

Then the Active Directory user:

> **"You don't need our directory for this part. AAP can ask Active Directory
> directly. Same idea: the group decides, and nobody made this person an account in
> AAP."**

If they ask about certificates: IdM issued the domain controller's here. Most
companies would use Microsoft's certificate service.

**Why this beat exists.** The automation platform can change every server, so its
access list matters more than any single server's.

---

## Beat 5 · The honest bits (15–17)

> **"Three things. This is one of each server; you'd want replicas. The trust goes
> one way, so this doesn't put IdM users on Windows. And these demo accounts share
> a password with no second factor, which you'd never do."**

---

## Beat 6 · Close (17–20)

> **"One place says who gets in. Git says why. And the server is the one that
> tells you it's true."**

Then one question from the [run sheet](run-sheet.md#landing-it).

---

## If you only get ten minutes

Keep Beats 2 and 3. Create `newhire` before you start, and only disable them
live.

---

## Where the words come from

Links are pinned to commits of `ericcames/sales.demos`.

| Claim | Source |
|---|---|
| A web operator may run three httpd commands and nothing else | [`idm_objects.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/group_vars/idmservers/idm_objects.yml) (`web-operators-httpd`) |
| The rule lives in git, and a job makes IdM match it | [`idm_config.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/idm_config.yml) |
| The form cannot make an administrator | [`idm_manage_user.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/idm_manage_user.yml) (header), and `idm_self_service_groups` in [`idm_objects.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/group_vars/idmservers/idm_objects.yml) |
| Creating takes about 20 seconds, disabling about 8 | Jobs 448 and 450 on sandbox, 2026-12-25. The server refused the user straight after |
| Nobody is copied from AD | [`idm_ad_trust.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/idm_ad_trust.yml) (header) |
| An AD group gets rights only when it is mapped | [`adservers/main.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/group_vars/adservers/main.yml) (`ad_idm_group_map`) |
| The auditor is read-only in AAP, and group changes apply at the next sign-in | [`idm_link_aap.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/idm_link_aap.yml) ("Map IdM groups to AAP access") |
| AAP asks AD directly, and an AD group decides the access | [`ad_link_aap.yml`](https://github.com/ericcames/sales.demos/blob/462920a93129427633c8e39b9abeca5a94ba31e4/playbooks/ad_link_aap.yml) (header), and `ad_aap_maps` in [`adservers/main.yml`](https://github.com/ericcames/sales.demos/blob/462920a93129427633c8e39b9abeca5a94ba31e4/playbooks/group_vars/adservers/main.yml) |
| Nobody made the AD user an account in AAP | [`ad_link_aap.yml`](https://github.com/ericcames/sales.demos/blob/462920a93129427633c8e39b9abeca5a94ba31e4/playbooks/ad_link_aap.yml) (`create_objects: true`): AAP adds them at their first sign-in |
| The trust is one way | [`idm_ad_trust.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/idm_ad_trust.yml) ("Trust the forest") |
| "The server is the one that tells you it's true" | [`idm_ad_trust.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/idm_ad_trust.yml) ("Ask PAM whether each AD user may sign in over SSH") |
