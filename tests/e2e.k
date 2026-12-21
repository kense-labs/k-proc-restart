import std;
import proc_restart from "..";

fn main() {
    var pol = proc_restart::RestartPolicy { window_sec: 10, max_crashes: 3, base_delay_ms: 100, max_delay_ms: 300, .. };
    var dec = proc_restart::RestartDecision { .. };
    // 01: 3 crashes within window -> 100ms, 200ms, 300ms (capped)
    assert(proc_restart::next_delay_ms(pol, 10) == 100 && !proc_restart::is_tripped(pol, 10));
    assert(proc_restart::evaluate_restart(pol, 10, dec) == 0 && dec.should_restart && dec.delay_ms == 100);
    assert(proc_restart::crashes_in_window(pol, 12) == 1 && proc_restart::next_delay_ms(pol, 12) == 200);
    assert(proc_restart::evaluate_restart(pol, 12, dec) == 0 && dec.delay_ms == 200);
    assert(proc_restart::evaluate_restart(pol, 14, dec) == 0 && dec.delay_ms == 300);
    assert(proc_restart::is_tripped(pol, 15) && proc_restart::next_delay_ms(pol, 15) == 0);

    // 02: 4th crash trips circuit breaker
    let rc_trip = proc_restart::evaluate_restart(pol, 15, dec);
    assert(rc_trip == 2 && !dec.should_restart && proc_restart::restart_diagnostic(rc_trip) == "crash loop circuit breaker tripped");

    // 03: after window expires, history resets cleanly
    assert(!proc_restart::is_tripped(pol, 100) && proc_restart::crashes_in_window(pol, 100) == 0);
    assert(proc_restart::evaluate_restart(pol, 100, dec) == 0 && dec.should_restart && dec.delay_ms == 100 && dec.window_crashes == 1);
    proc_restart::reset_history(pol);
    assert(proc_restart::crashes_in_window(pol, 10) == 0);

    // 04: invalid policy & clock regression diagnostics
    var bad_pol = proc_restart::RestartPolicy { window_sec: 0, .. };
    let rc_cfg = proc_restart::evaluate_restart(bad_pol, 10, dec);
    assert(rc_cfg == 1 && proc_restart::restart_diagnostic(rc_cfg) == "invalid restart policy or clock regression");
    assert(proc_restart::evaluate_restart(pol, 100, dec) == 0);
    assert(proc_restart::evaluate_restart(pol, 50, dec) == 1);
    assert(proc_restart::restart_diagnostic(0) == "ok");
    print("E2E OK");
}
