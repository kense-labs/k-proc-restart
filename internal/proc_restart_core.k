namespace proc_restart_core;
import std;

inline fn exp_delay(base_ms: i64, max_ms: i64, attempt: i64) -> i64 {
    var d = base_ms;
    var step: i64 = 1;
    while step < attempt && d < max_ms {
        d *= 2;
        step += 1;
    }
    return if d > max_ms { max_ms } else { d };
}
