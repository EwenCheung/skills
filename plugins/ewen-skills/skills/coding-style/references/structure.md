# Structure follows the feature

- **Existing project.** Trace one similar change from entry point through storage to test. Extend those conventions. A folder preference alone never justifies a migration.
- **Walking skeleton.** Prove the smallest path runs. For a local list, render one item and exercise the page. Add persistence with the first feature that needs it. Leave empty service layers, accounts and databases out until needed.
- **Vertical slice.** Group code that changes together. A slice can span UI, logic and data. For “a booked slot disappears for everyone”, let the database refuse a second booking. Two people booking at once expose a check that lives only in the page. Confirm existing bookings still load and that cancelling frees the slot.
- **Boundaries.** Expose a small public operation. Keep ownership of data, failures and side effects clear. If two slices share a format, agree on backward compatibility before parallel work. Test the integrated flow after combining them.
