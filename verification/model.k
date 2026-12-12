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
}
