# Alerts I can trust

## The goal

I wanted a Discord message when something goes wrong, and silence when it doesn't. An alert that cries wolf gets ignored, and then it's useless on the day it matters.

## What I built

- **Uptime Kuma** checks the six main services every minute.
- **Healthchecks.io** listens for check-ins from the server. If they stop, it messages me, even if the whole server is off.
- **Scripts** look at the backups, the disks and the off-site copy, and report what they find.

## The hard part: getting the timing right

Sending alerts was the easy part. Making them mean something took much longer.

| Risk | What I did |
|---|---|
| One slow response looks like an outage | Uptime Kuma tries three more times before it messages me |
| The same problem sends message after message | Healthchecks.io only messages me when something **changes**, not on every check |
| The backup check runs before a slow backup finishes | Moved the check from 10 PM to 11 PM. The backup starts at 9 PM |
| One brief hiccup reading the backups | The script on my PC tries three times, a minute apart, before raising an alarm |
| My PC was only asleep | Late copies wait quietly at first, and only alert if it goes on too long |

**Too quiet is a problem too.** One of my backup checks could have taken about three days to tell me that copies had stopped. Shortening its grace time from a day to two hours brought that down a lot.

## Proving it works

I didn't want to find out during a real failure. The disk check lets me pretend the limit is 1%, so everything counts as full:

```bash
LIMIT=1 ssd-check    # should send an alert
ssd-check            # should send the all-clear
```

![Testing the disk alert](../images/ssd-alert-test.png)

## What I learned

- Decide what **normal** looks like first, including how late something can be before it matters.
- Test the alert **and** the recovery message.
- Something has to watch the watcher. If a check stops running, that should raise an alarm as well.
