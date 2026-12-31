# One example, three readers

These facts are fictional. Use the actual project's evidence.

**VP.** The clinic's booking page now refuses a slot that was just taken, so patients no longer arrive to a double booking. Verified with two browsers booking the same slot. Bookings made by phone are outside this release and we have no complaint data yet.

**Owner.** Two people can no longer book the same slot. We verified the second one sees the next free time. Next, test a cancellation while someone else is booking.

**New teammate.** Patients book a time online and reception sees it at once. We kept the existing calendar table so reception's screen did not have to change. The database itself allows one booking per doctor and start time, because a check in the page alone would let two quick clicks through. We verified that case with two browsers. Use the test calendar to cancel a booking while a second browser is on the same slot next. The slot should reopen once. That check is still pending.
