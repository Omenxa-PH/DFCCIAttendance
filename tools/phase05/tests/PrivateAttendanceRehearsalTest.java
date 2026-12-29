package com.omnexa.oneflock.phase05android;

final class PrivateAttendanceRehearsalTest {
    public static void main(String[] args) {
        var rehearsal = new PrivateAttendanceRehearsal();
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.NO_ACCEPTED_CHECK);
        rehearsal.comparisonFinished(0.8, false);
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.NO_ACCEPTED_CHECK);
        rehearsal.comparisonFinished(Double.NaN, true);
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.NO_ACCEPTED_CHECK);
        rehearsal.comparisonFinished(0.8, true);
        check(rehearsal.confirmSimulatedOutcome(false), PrivateAttendanceRehearsal.Receipt.NO_ACCEPTED_CHECK);
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.NO_ACCEPTED_CHECK);
        rehearsal.comparisonFinished(0.8, true);
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.RECORDED);
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.ALREADY_RECORDED);
        rehearsal.clear();
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.NO_ACCEPTED_CHECK);
        rehearsal.comparisonFinished(0.8, true);
        rehearsal.clear();
        check(rehearsal.confirmSimulatedOutcome(true), PrivateAttendanceRehearsal.Receipt.NO_ACCEPTED_CHECK);
        System.out.println("Private attendance rehearsal tests passed.");
    }

    private static void check(PrivateAttendanceRehearsal.Receipt actual, PrivateAttendanceRehearsal.Receipt expected) {
        if (actual != expected) throw new AssertionError("Expected " + expected + ", got " + actual);
    }
}
