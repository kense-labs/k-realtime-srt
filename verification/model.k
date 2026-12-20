import std;
import realtime_srt from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let seqs = [9, 10, 12, 18];
    let delays = [50, 120, 121];
    for si in 4 {
        for di in 3 {
            var rx = realtime_srt::new_receiver(10, 8, 120);
            let r = realtime_srt::receive_stream(rx, seqs[si], 1000, 1000 + delays[di]);
            let exp = seqs[si] >= 10 && seqs[si] < 18 && delays[di] <= 120;
            let post = if exp {
                r.rc == 0 && r.nak_missing == (seqs[si] - 10) && rx.rcv_base == (if seqs[si] == 10 { 11 } else { 10 })
            } else {
                r.rc != 0 && rx.rcv_base == 10
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
