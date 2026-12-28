# Objections and questions: Identity with IdM and Active Directory

Rules for using this:

- **Answer the question that was asked**, then stop.
- **If the answer is "it doesn't do that", say so first**, then say what it does
  do.
- Everything here is checkable in a public repository. If you are not sure, say
  "let me check" and check.

---

## "We already have Active Directory."

> **"Keep it. Your people stay there, and so do their passwords. This decides what
> they get on Linux: which servers, and which commands. You saw a Windows account
> sign in, and nobody copied it."**

---

## "Can AAP use our AD without IdM?"

> **"Yes. That's how it works here: AAP asks Active Directory directly over an
> encrypted connection, and your AD groups decide who gets what. IdM isn't in that
> path."**

If they ask: IdM issued the domain controller's certificate in this demo. They would
normally use their own certificate service.

---

## "Can't Linux join AD directly?"

> **"Yes, and if all you need is sign-in, that's simpler. IdM earns its place when
> you want the Linux rules, like sudo and who may reach which server, managed by
> the Linux team without asking for changes in AD."**

---

## "Do we need another licence?"

> **"IdM comes with a RHEL subscription. You pay for the servers it runs on."**

Do not go further than that from memory. Offer to have the account team confirm.

---

## "What does Ansible add? IdM has its own web page."

> **"The page is fine for looking. Ansible makes the rules match git, so there's a
> review and a history, and it checks the answer on the server afterwards. It also
> built both directories."**

---

## "What if IdM is down?"

> **"In this demo, one server is one server. In production you run replicas. Joined
> servers also remember people who signed in before, but I haven't shown you that,
> so test it."**

---

## "What if someone changes a rule by hand?"

> **"The next run puts HBAC and sudo rules back to what git says. It doesn't remove
> people it doesn't know, because the self-service form adds those."**

---

## "What does the trust let AD do to us, or us to AD?"

> **"IdM trusts AD, not the other way around. AD users can be given access here.
> IdM accounts get nothing in AD."**

---

## "Does this do multi-factor?"

> **"Not in this demo. IdM supports it. I'd rather show you properly than wave at
> it."**

---

## "Where are the passwords?"

> **"In AAP credentials, encrypted. Not in git. The account AAP uses to read the
> directory gets a new password every time that job runs, and nobody ever sees
> it."**

---

## "Can I have it?"

> **"Yes. It's public: the playbooks, the Terraform and the workflows."**

[github.com/ericcames/sales.demos](https://github.com/ericcames/sales.demos)

---

## Questions to ask *them*

**After the new hire:**

- Who removes access when someone leaves, and how do they know they are done?

**After Active Directory:**

- Who would own the mapping between AD groups and Linux rights?

**Before the close:**

- If an auditor asked for your sudo rules today, what would you hand them?

---

## Things not to say

- **"Single sign-on."** People type their password for each sign-in here.
- **"This replaces AD."** It does not.
- **"Instant."** Say how long it took on the screen.
- **"Zero trust."** It invites an argument this demo cannot settle.
