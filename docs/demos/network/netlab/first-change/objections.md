# Objections and questions: Your first network change

The rules from the [Network Lab](../objections.md) apply: answer the question that
was asked, and say "it doesn't do that" first when it doesn't.

---

## "What if it pushes the wrong thing to every device?"

> **"The commands are on screen before anything is sent, and one person approves
> them. This run is about one device. You choose how many."**

---

## "We can write a script that does this."

> **"You can, and you may already have one. What's harder to script is who may run
> it, who said yes, and the record afterwards. That's what this adds."**

---

## "What if the fix fails halfway?"

> **"Then the proof fails, the run goes red, and the incident stays open. It never
> says 'done' just because it tried."**

---

## "Does it work with ServiceNow?"

> **"Yes, you just saw it. Ansible has a supported collection for it. And if
> ServiceNow is down, the repair still runs."**

---

## "Does it notice the change by itself?"

> **"Not in this demo. I started it. You can put the check on a schedule today.
> Starting it from the device's own log message is the next version."**

---

## "Can it do more than time servers?"

> **"Yes. The vendors' collections cover logging, access lists, interfaces, routing
> and more, in the same way. Time servers are a good first one, because getting it
> wrong doesn't stop traffic."**

---

## "Is there AI deciding what to change?"

> **"No. The fix is worked out from the written standard. A person approves it."**

---

## Things not to say

- **"Self-healing."** A person approved it, and that is the selling point.
- **"All your devices."** It covers two vendors here.
- **"It follows your change process."** It opened an incident. A change request
  would be a different step.
