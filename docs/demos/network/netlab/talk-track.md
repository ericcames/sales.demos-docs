# Talk track: Network Lab

**Rehearse from this. Present from [`run-sheet.md`](run-sheet.md).**

---

## Who is in the room

**You are the pre-sales engineer.** You do not have to be a network person, and
you should not pretend to be one.

**They are network engineers**, often with their manager. They know their main
vendor by heart and look up the others. Many have been told that automation is
coming for their job.

| They do not care about | They care intensely about |
|---|---|
| YAML | Whether this can take the network down |
| How servers are patched | Who changed what, and when |
| One more vendor's dashboard | The device only one person understands |

Two delivery notes:

- **Say "it only reads" early, and mean it.** It is true for every job in this
  demo.
- **Let them correct you.** If someone explains OSPF to you, you are winning.

---

## Beat 1 · Two vendors, two languages (0–3)

> **"I've got two devices here. On the left a Cisco, on the right a Juniper. I'm
> going to ask both the same thing: what are you connected to? ... Same question.
> Two companies, two commands, two answers that look nothing alike. Who on your
> team knows both?"**

**Why this beat exists.** The problem has to be theirs before the answer is
interesting.

**Transition:** *"Let's ask all four at once."*

---

## Beat 2 · One question, four answers (3–5)

> **"One playbook, three vendors. It logs in the way you do and asks. And it only
> reads, so it can't break anything. That's why it's a good first thing to
> automate."**

**Why this beat exists.** It lowers the risk before anything else is discussed.

**Transition:** *"A table's fine for us. Your manager wants a picture."*

---

## Beat 3 · The picture nobody has to draw (5–7)

> **"When was your network diagram last right? ... This wasn't drawn. The devices
> were asked, a minute ago. Run it every morning and it's right every morning."**

**Why this beat exists.** It is the first thing here a manager would pay for.

**Transition:** *"So now we know what it looks like. What happens when it
changes?"*

---

## Beat 4 · The change nobody mentioned (7–11)

> **"It's Friday. Someone logs in, fixes something, and goes home. No ticket."**

Type the change, launch the backup, open the commit:

> **"There it is. One line, on this device, and we know when. Nobody had to
> confess."**

**Why this beat exists.** Every network team has lost a Monday to this.

---

## Beat 5 · The honest bits (11–12)

> **"Three things. These are virtual devices: the vendors' real software, without
> the hardware. Nothing I did changed a device from Ansible; that's the next
> demo, and it asks for approval first. And see this second box? The jobs ran
> there, on a small server beside the devices. AAP isn't even in the same data
> center."**

---

## Beat 6 · Close (12–15)

> **"One question, three vendors, one answer. And a history of every device you
> own."**

Then one question from the [run sheet](run-sheet.md#landing-it).

---

## If you only get five minutes

Beats 1 and 2. Log in before the meeting, so you start with both answers on the
screen.

---

## Where the words come from

Links are pinned to commit `672aeae` of `ericcames/sales.demos`.

| Claim | Source |
|---|---|
| One playbook asks all three vendors | [`netlab_facts.yml`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/playbooks/netlab_facts.yml) |
| It only reads | [`tasks/netlab_facts.yml`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/playbooks/tasks/netlab_facts.yml) (facts modules only) |
| The report is read from the devices each time | [`netlab_report.yml`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/playbooks/netlab_report.yml) ("Read each router") |
| A backup is one commit, and only when something changed | [`netlab_backup.yml`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/playbooks/netlab_backup.yml) ("Commit and push") |
| Cisco's stored password is blanked in backups | [`netlab_backup.yml`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/playbooks/netlab_backup.yml) ("Put each configuration in its folder") |
| The jobs run beside the devices | [`controller_templates.yml`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/inventory/group_vars/aap/controller_templates.yml) (`instance_groups` on the `Network Lab` templates) |
| AAP connects out to the node | [`netlab_join_node.yml`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/playbooks/netlab_join_node.yml) (header) |
| Every time quoted | Measured. See [architecture.md § Timing](architecture.md#timing) |
