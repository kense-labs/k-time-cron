import std;
import time_cron from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let specs = ["* * * * *", "*/5 * * * *", "*/10 * * * *", "*/30 * * * *", "0 * * * *", "60 * * * *", "*/0 * * * *", "* -1 * * *"];
    let periods = [60, 300, 600, 1800, 3600]; var k = 0;
    for i in specs.len { for j in 41 {
        let start = (j - 20) * 90; var value = 123; let rc = time_cron::next_run(specs[i], start, value);
        let want = i < 5; var ok = rc == 1 && value == 123;
        if want { let period = periods[i]; let expected = start + period - ((start + 3600) % period); ok = value == expected; }
        law(k, want, rc == 0, ok); k += 1;
    } }
    // Fixed UTC slots. The oracle uses slot arithmetic only, independent of calendar search.
    for history in 1024 {
        var job = time_cron::Schedule { .. };
        var post = time_cron::start(job, "0 */12 * * *", -1) == 0;
        var at = 0; var due = 0; var active = -1; var input = history;
        for step in 5 {
            let op = input % 4; input = input / 4;
            if op < 2 {
                if op == 1 { at += 2; }
                var ticket = -9;
                let rc = time_cron::tick(job, at * 43200, ticket);
                if at < due {
                    if rc != 5 || ticket != -9 { post = false; }
                } else {
                    if active < 0 {
                        active = due;
                        if rc != 0 || ticket != active * 43200 { post = false; }
                    } else if rc != 6 || ticket != -9 { post = false; }
                    due = at + 1;
                }
            } else {
                let id = if op == 2 { active } else { -1 };
                let rc = time_cron::finish(job, id * 43200);
                if id < 0 { if rc != 7 { post = false; } }
                else { if rc != 0 { post = false; } active = -1; }
            }
            if job.due != due * 43200 || job.busy != (active >= 0) || (active >= 0 && job.active != active * 43200) { post = false; }
        }
        law(k, active >= 0, job.busy, post); k += 1;
    }
}
