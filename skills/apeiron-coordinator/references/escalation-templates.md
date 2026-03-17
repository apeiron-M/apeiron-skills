# Escalation Message Templates

Generate the message, let the human review and send.

---

## Level 1: Nudge (3 days before deadline)

**Subject:** Quick check — {dependency description}

```
Hey {owner} —

Just checking in on "{dependency_description}". We have {deadline_event}
on {deadline_date} and this is on the critical path.

Current status on our end: {status}. Any update on your side?

Thanks!
```

## Level 2: Urgent (1 day before deadline)

**Subject:** Needed by tomorrow — {dependency description}

```
Hey {owner} —

Flagging this as urgent: "{dependency_description}" is due by
{deadline_date} for {deadline_event}, and it's currently {status}.

Can you confirm it'll be ready? If there's a blocker, let's hop on a
quick call today so we can figure out a plan B before the deadline.

Let me know!
```

## Level 3: Escalate (past deadline or critical blocker)

**Subject:** {deadline_event} at risk — need alignment on {dependency description}

```
Hey {owner} (cc: {stakeholder}) —

"{dependency_description}" was due {deadline_date} and is currently
{status}. This is blocking {downstream_impact}.

We need one of:
1. Delivery by {new_proposed_date}
2. A workaround we can implement on our side
3. Scope adjustment for {deadline_event}

Can we align on this today? Happy to jump on a call whenever works.
```

## Scope Adjustment Notification

When a dependency won't be met and the demo/deadline scope needs to change:

**Subject:** Scope update for {deadline_event}

```
Team —

Quick heads up: {dependency_description} won't land in time for
{deadline_event} on {deadline_date}.

What we'll show instead:
- {adjusted scope item 1}
- {adjusted scope item 2}

What's deferred to next cycle:
- {deferred item}

{owner} is targeting {new_date} for the remaining piece.
No action needed from anyone else — just keeping visibility.
```
