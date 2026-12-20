import std;
import proc_restart from "..";

fn main() {
    var pol = proc_restart::RestartPolicy { window_sec: 10, max_crashes: 3, base_delay_ms: 100, max_delay_ms: 300, .. };
    var dec = proc_restart::RestartDecision { .. };
    // 01: 3 crashes within window -> 100ms, 200ms, 300ms (capped)
    assert(proc_restart::evaluate_restart(pol, 10, dec) == 0 && dec.should_restart && dec.delay_ms == 100);
    assert(proc_restart::evaluate_restart(pol, 12, dec) == 0 && dec.delay_ms == 200);
    assert(proc_restart::evaluate_restart(pol, 14, dec) == 0 && dec.delay_ms == 300);

    // 02: 4th crash trips circuit breaker
    let rc_trip = proc_restart::evaluate_restart(pol, 15, dec);
    assert(rc_trip == 2 && !dec.should_restart && proc_restart::restart_diagnostic(rc_trip) == "crash loop circuit breaker tripped");

    // 03: after window expires, history resets cleanly
    assert(proc_restart::evaluate_restart(pol, 100, dec) == 0 && dec.should_restart && dec.delay_ms == 100 && dec.window_crashes == 1);
    print("E2E OK");
}
