# ADR-0009 · Explicit service check-in window

**Implemented for development review · S03, S09–S13, S16, S20–S21**

A scheduled worship service still defaults to its scheduled start and end as the check-in window. Staff opening that scheduled window should see its dates and zone. Administrators may replace the operational window on a scheduled or open occurrence using **Start check-in now**. The UI offers 15, 30, 60 or 120 minutes. This operation records the new UTC window, changes the occurrence to open in the same transaction, and appends a minimal audit entry. It preserves the service's planned start, end, zone and local date. Closed and canceled occurrences are ineligible.

The opening boundary is inclusive and the closing boundary is exclusive. The repository rechecks the effective bounds and status before saving attendance. The same canonical record remains in place if the window changes.

Schema 6 adds nullable window columns to existing service occurrences. A null window uses the service's original schedule. Earlier stores already receiving newly created service tables get the columns on creation. Prior versions cannot open schema 6. Follow existing recovery approval before a field upgrade.
