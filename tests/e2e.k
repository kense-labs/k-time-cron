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
    print("E2E OK");
}
