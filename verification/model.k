import std;
import proc_restart from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for max_c in 1..4 {
        for prior in 0..4 {
            for expired in 0..2 {
                var pol = proc_restart::RestartPolicy { window_sec: 10, max_crashes: max_c, base_delay_ms: 50, max_delay_ms: 400, .. };
                let pre_n = if prior > max_c { max_c } else { prior };
                for i in pre_n {
                    var tmp = proc_restart::RestartDecision { .. };
                    let _ = proc_restart::evaluate_restart(pol, 10 + i, tmp);
                }
                let now = if expired == 1 { 100 } else { 15 };
                let active_before = if expired == 1 { 0 } else { pre_n };
                let want = active_before < max_c;
                var dec = proc_restart::RestartDecision { .. };
                let rc = proc_restart::evaluate_restart(pol, now, dec);
                var ok = true;
                if want {
                    if rc != 0 || !dec.should_restart || dec.delay_ms < 50 || dec.delay_ms > 400 { ok = false; }
                } else {
                    if rc != 2 || dec.should_restart || dec.delay_ms != 0 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
    var pol = proc_restart::RestartPolicy { window_sec: 10, max_crashes: 2, base_delay_ms: 50, max_delay_ms: 400, .. };
    var dec = proc_restart::RestartDecision { .. };
    let d1 = proc_restart::next_delay_ms(pol, 10);
    let _ = proc_restart::evaluate_restart(pol, 10, dec);
    let _ = proc_restart::evaluate_restart(pol, 11, dec);
    law(k, true, d1 == 50 && proc_restart::is_tripped(pol, 12), proc_restart::crashes_in_window(pol, 12) == 2 && proc_restart::next_delay_ms(pol, 12) == 0); k += 1;
    proc_restart::reset_history(pol);
    law(k, true, !proc_restart::is_tripped(pol, 5), proc_restart::crashes_in_window(pol, 5) == 0 && proc_restart::next_delay_ms(pol, 5) == 50); k += 1;
}
