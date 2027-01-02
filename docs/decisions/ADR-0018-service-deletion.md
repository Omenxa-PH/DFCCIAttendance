# ADR-0018 Service deletion

Staff can delete a service after confirmation when its check-in window is closed and it has no attendance history. A reversed check-in remains history. The authenticated deleteService action rechecks those conditions and removes any kiosk assignment in the same transaction.

The store keeps a closed service row and a deletion marker so a stale browser cannot reuse the deleted ID for a different occurrence. Updated lists, reports and weekly scheduling ignore the marker's service. The marker table is created on startup. Existing rows require no migration. A rollback to an older build may list deleted services as Closed because it ignores markers, but they remain ineligible for kiosk check-in. Returning to the updated build hides those rows again.
