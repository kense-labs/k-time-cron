import std;
import time_cron from "..";
fn main() {
    var t = 123; assert(time_cron::next_run("0 0 1 1 *", -1, t) == 0 && t == 0);
    assert(time_cron::next_run("0 0 29 2 *", 0, t) == 0 && t == 68169600);
    assert(time_cron::next_run("*/15 0-4,9 * * 1-5", 0, t) == 0 && t == 900);
    assert(time_cron::next_run("0 0 * * 7", 0, t) == 0 && t == 259200);
    assert(time_cron::next_run("0 0 2 * 7", 0, t) == 0 && t == 86400);
    let bad = ["", "0 0 * *", "0 0 * * *,", "* 24 * * *", "* * * * 8", "*/0 * * * *", "4-2 * * * *", "* * * * * *", "9a * * * *", "3/5 * * * *"];
    for s in bad { assert(time_cron::cron_diagnostic(time_cron::next_run(s, 0, t)) == "invalid expression" && t == 86400); }
    assert(time_cron::next_run("0 0 30 2 *", 0, t) == 3 && t == 86400);
    assert(time_cron::next_run("* * * * *", 253402300799, t) == 3 && t == 86400);
    assert(time_cron::next_run("* * * * *", 253402300800, t) == 2 && t == 86400);
    var b = 1; assert(time_cron::next_run("0 0 1 1 *", -1, b) == 0 && b == 0 && t == 86400);
    var job = time_cron::Schedule { .. }; var other = time_cron::Schedule { .. };
    var ticket = -99;
    assert(time_cron::tick(job, 0, ticket) == 4 && ticket == -99);
    assert(time_cron::start(job, "0 0 30 2 *", 0) == 3 && job.spec.len == 0);
    var expr = str("0 */12 * * *");
    assert(time_cron::start(job, expr, -1) == 0 && job.due == 0);
    expr.clear();
    assert(time_cron::start(job, "* * * * *", 0) == 4 && job.due == 0);
    assert(time_cron::tick(job, -1, ticket) == 5 && ticket == -99);
    assert(time_cron::tick(job, 0, ticket) == 0 && ticket == 0 && job.due == 43200);
    assert(time_cron::tick(job, 43200, ticket) == 6 && ticket == 0 && job.due == 86400);
    assert(time_cron::tick(job, 253402300800, ticket) == 2 && job.due == 86400);
    assert(time_cron::start(other, "0 */5 * * *", 72000) == 0 && other.due == 86400);
    assert(time_cron::tick(other, 130000, ticket) == 0 && ticket == 86400 && other.due == 140400);
    assert(time_cron::finish(job, ticket) == 7 && job.busy);
    assert(time_cron::finish(job, 0) == 0 && time_cron::finish(job, 0) == 7);
    assert(time_cron::tick(job, 86400, ticket) == 0 && ticket == 86400);
    assert(time_cron::finish(job, 0) == 7 && job.busy && other.busy);
    var last = time_cron::Schedule { .. };
    assert(time_cron::start(last, "* * * * *", 253402300739) == 0);
    assert(time_cron::tick(last, 253402300740, ticket) == 0 && last.exhausted);
    assert(time_cron::finish(last, ticket) == 0 && time_cron::tick(last, 253402300799, ticket) == 5);
    print("E2E OK");
}
