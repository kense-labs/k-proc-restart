namespace proc_restart;
import std;
import .internal.proc_restart_core;

struct RestartDecision {
    should_restart: bool = false,
    delay_ms:       i64  = 0,
    window_crashes: i64  = 0,
}

struct RestartPolicy {
    window_sec:    i64     = 60,
    max_crashes:   i64     = 3,
    base_delay_ms: i64     = 100,
    max_delay_ms:  i64     = 1000,
    last_sec:      i64     = 0,
    hist_len:      i64     = 0,
    hist:          i64[16] = [0; 16],
}

inline fn restart_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid restart policy or clock regression"; }
    return "crash loop circuit breaker tripped";
}

inline fn reset_history(pol: RestartPolicy&) {
    pol.hist_len = 0;
    pol.last_sec = 0;
}

inline fn crashes_in_window(pol: RestartPolicy&, now_sec: i64) -> i64 {
    if now_sec < pol.last_sec { return -1; }
    var count: i64 = 0;
    for i in pol.hist_len {
        if now_sec - pol.hist[(i) & 15] <= pol.window_sec {
            count += 1;
        }
    }
    return count;
}

inline fn is_tripped(pol: RestartPolicy&, now_sec: i64) -> bool {
    let c = crashes_in_window(pol, now_sec);
    return c >= pol.max_crashes;
}

inline fn next_delay_ms(pol: RestartPolicy&, now_sec: i64) -> i64 {
    if pol.window_sec < 1 || pol.max_crashes < 1 || pol.max_crashes > 16 || pol.base_delay_ms < 1 || pol.max_delay_ms < pol.base_delay_ms {
        return 0;
    }
    let c = crashes_in_window(pol, now_sec);
    if c < 0 || c >= pol.max_crashes { return 0; }
    return proc_restart_core::exp_delay(pol.base_delay_ms, pol.max_delay_ms, c + 1);
}

inline fn evaluate_restart(pol: RestartPolicy&, now_sec: i64, out: RestartDecision&) -> i64 {
    out = RestartDecision { .. };
    if pol.window_sec < 1 || pol.max_crashes < 1 || pol.max_crashes > 16 || pol.base_delay_ms < 1 || pol.max_delay_ms < pol.base_delay_ms {
        return 1;
    }
    if now_sec < pol.last_sec {
        return 1;
    }
    pol.last_sec = now_sec;
    // Prune timestamps outside [now_sec - window_sec, now_sec]
    var kept: i64 = 0;
    for i in pol.hist_len {
        if now_sec - pol.hist[(i) & 15] <= pol.window_sec {
            pol.hist[(kept) & 15] = pol.hist[(i) & 15];
            kept += 1;
        }
    }
    pol.hist_len = kept;
    let in_window = kept;
    if in_window >= pol.max_crashes {
        out = RestartDecision { should_restart: false, delay_ms: 0, window_crashes: in_window };
        return 2;
    }
    pol.hist[(pol.hist_len) & 15] = now_sec;
    pol.hist_len += 1;
    let d = proc_restart_core::exp_delay(pol.base_delay_ms, pol.max_delay_ms, pol.hist_len);
    out = RestartDecision { should_restart: true, delay_ms: d, window_crashes: pol.hist_len };
    return 0;
}
