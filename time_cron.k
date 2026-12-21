namespace time_cron;
import std;
import .internal.time_civil;
inline fn cron_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid expression"; } if rc == 2 { return "outside years 1-9999"; } if rc == 3 { return "no occurrence"; } if rc == 4 { return "invalid schedule state"; } if rc == 5 { return "not due"; } if rc == 6 { return "skipped while busy"; } if rc == 7 { return "stale completion"; } return "unknown"; }
inline fn number(s: const u8[:], p: i64&) -> i64 {
    var i = p;
    if i < 0 { return -1; } let start = i; var value = 0;
    while i < s.len && s[i] >= 48 && s[i] <= 57 { value = value * 10 + ((s[i] as i64) - 48); if value > 60 { return -1; } i += 1; }
    p = i; return if i == start { -1 } else { value };
}
inline fn field(s: const u8[:], idx: i64, bits: bool[>..]&) -> bool {
    if idx < 0 || idx > 4 || bits.len < 300 { return false; }
    const LOWS: i64[5] = [0, 0, 1, 1, 0]; const HIGHS: i64[5] = [59, 23, 31, 12, 7];
    let low = LOWS[idx]; let high = HIGHS[idx]; var p = 0;
    while p >= 0 && p < s.len {
        var a = low; var b = high; var step = 1; var single = false;
        if s[p] == 42 { p += 1; } else {
            a = number(s, p); b = a; single = true;
            if p >= 0 && p < s.len && s[p] == 45 { p += 1; b = number(s, p); single = false; }
            if a < low || b < a || b > high { return false; }
        }
        if p >= 0 && p < s.len && s[p] == 47 { p += 1; if single { return false; } step = number(s, p); if step < 1 { return false; } }
        while a <= b { let bi = idx * 60 + a; if bi >= 0 && bi < bits.len { bits[bi] = true; } a += step; }
        if p == s.len { return true; } if p < 0 || p >= s.len || s[p] != 44 { return false; } p += 1;
    }
    return false;
}
inline fn blank(c: u8) -> bool { return c == 32 || c == 9; }
// Strictly after the supplied UTC second. Day and weekday are OR when both restricted.
inline fn next_run(expr: const u8[:], after: i64, result: i64&) -> i64 {
    if after < -62135596800 || after > 253402300799 { return 2; }
    var bits: bool[>..] = []; bits.resize(300, false);
    var pos = 0; var dom = false; var dow = false;
    for i in 5 {
        while pos < expr.len && blank(expr[pos]) { pos += 1; }
        let start = pos; while pos < expr.len && !blank(expr[pos]) { pos += 1; }
        let s = if start >= 0 && start <= pos && pos <= expr.len { expr[start..pos] } else { expr[0..0] };
        if !field(s, i, bits) { return 1; }
        if i == 2 { dom = s != "*"; } if i == 4 { dow = s != "*"; }
    }
    while pos < expr.len && blank(expr[pos]) { pos += 1; } if pos != expr.len { return 1; }
    let first = (after + 62135596800) / 86400; var day = first;
    while day < 3652059 && day <= first + 146097 {
        var d = time_civil::Date { .. }; if time_civil::from_ordinal(day, d) != 0 { return 2; }
        let wd = (day + 1) % 7;
        let widx = 240 + wd; let didx = 120 + d.day; let midx = 180 + d.month;
        let week = (widx >= 0 && widx < bits.len && bits[widx]) || (wd == 0 && 247 < bits.len && bits[247]);
        let date = didx >= 0 && didx < bits.len && bits[didx];
        let matches = if dom && dow { date || week } else { date && week };
        if midx >= 0 && midx < bits.len && bits[midx] && matches {
            let midnight = (day - 719162) * 86400;
            for h in 24 { if 60 + h < bits.len && bits[60 + h] { for m in 60 { if m < bits.len && bits[m] {
                let t = midnight + h * 3600 + m * 60; if t > after { result = t; return 0; }
            } } } }
        }
        day += 1;
    }
    return 3;
}

// A single event loop owns the schedule. Workers return their due second to finish.
struct Schedule {
    spec:      u8[..512] = "",
    due:       i64       = 0,
    busy:      bool      = false,
    active:    i64       = 0,
    exhausted: bool      = false,
}
inline fn start(job: Schedule&, expr: const u8[:], now: i64) -> i64 {
    if job.spec.len != 0 { return 4; }
    if expr.len > 512 { return 1; }
    var due = 0;
    let rc = next_run(expr, now, due);
    if rc != 0 { return rc; }
    job.spec.append(expr);
    job.due = due;
    return 0;
}
// A delayed wake consumes missed slots once. Never queue another run while busy.
inline fn tick(job: Schedule&, now: i64, ticket: i64&) -> i64 {
    if job.spec.len == 0 { return 4; }
    if now < -62135596800 || now > 253402300799 { return 2; }
    if job.exhausted || now < job.due { return 5; }
    var next = 0;
    let rc = next_run(job.spec, now, next);
    if rc != 0 && rc != 3 { return rc; }
    let due = job.due;
    job.exhausted = rc == 3;
    job.due = next;
    if job.busy { return 6; }
    ticket = due;
    job.busy = true;
    job.active = due;
    return 0;
}
inline fn finish(job: Schedule&, ticket: i64) -> i64 {
    if !job.busy || ticket != job.active { return 7; }
    job.busy = false;
    return 0;
}
