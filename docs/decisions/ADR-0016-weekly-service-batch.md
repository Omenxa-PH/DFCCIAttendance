# ADR-0016 Weekly service batch

Staff can create a batch of weekly services from the selected Asia/Manila date and time through the same calendar date of the next month, inclusive. If the next month is shorter, the window ends on its last day. The authenticated attendance API adds a scheduleMonth action. It uses one SQLite transaction and skips existing service names and start times, preserving their IDs and state. Added services start as Scheduled and leave the kiosk assignment as it was. The existing one-off action and stored representation are compatible.

This is finite batch creation under S08/T08. Rolling back the web build removes the batch action and leaves previously created occurrences available as ordinary scheduled services. It does not rewrite or remove attendance history.
