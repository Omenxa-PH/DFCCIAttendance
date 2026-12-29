package com.omnexa.oneflock.phase05android;

/** An in-memory ledger for a single synthetic occurrence and attendee. */
final class PrivateAttendanceRehearsal {
    enum Receipt { RECORDED, ALREADY_RECORDED, NO_ACCEPTED_CHECK }

    private boolean comparisonReady;
    private boolean recorded;

    void comparisonFinished(double similarity, boolean livenessOutputAvailable) {
        comparisonReady = Double.isFinite(similarity) && livenessOutputAvailable;
    }

    Receipt confirmSimulatedOutcome(boolean accepted) {
        if (!accepted) {
            comparisonReady = false;
            return Receipt.NO_ACCEPTED_CHECK;
        }
        if (recorded) return Receipt.ALREADY_RECORDED;
        if (!comparisonReady) return Receipt.NO_ACCEPTED_CHECK;
        comparisonReady = false;
        recorded = true;
        return Receipt.RECORDED;
    }

    boolean comparisonReady() { return comparisonReady; }

    boolean recorded() { return recorded; }

    void clear() {
        comparisonReady = false;
        recorded = false;
    }
}
