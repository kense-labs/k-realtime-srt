import std;
import realtime_srt from "..";

fn main() {
    // 01: in-order packet advances rcv_base; gap packet triggers NAK
    var rx = realtime_srt::new_receiver(10, 8, 120);
    let r1 = realtime_srt::receive_stream(rx, 10, 1000, 1120);
    assert(r1.ok && r1.nak_missing == 0 && r1.rcv_base == 11);
    let r2 = realtime_srt::receive_stream(rx, 13, 1050, 1100);
    assert(r2.ok && r2.nak_missing == 2 && r2.rcv_base == 11 && rx.nak_count == 2);

    // 02: diagnostics for TSBPD too-late, old seq, flow window overflow
    let e1 = realtime_srt::receive_stream(rx, 11, 1000, 1121);
    assert(!e1.ok && e1.rc == 3 && realtime_srt::srt_diagnostic(e1.rc) == "tsbpd_too_late_to_play_dropped");
    let e2 = realtime_srt::receive_stream(rx, 9, 1100, 1110);
    assert(!e2.ok && e2.rc == 1 && realtime_srt::srt_diagnostic(e2.rc) == "packet_before_rcv_base_dropped");
    let e3 = realtime_srt::receive_stream(rx, 19, 1100, 1110);
    assert(!e3.ok && e3.rc == 2 && realtime_srt::srt_diagnostic(e3.rc) == "packet_exceeds_flow_window");

    // 03: retransmitted 11 arrives within TSBPD
    let r3 = realtime_srt::receive_stream(rx, 11, 1080, 1150);
    assert(r3.ok && r3.rcv_base == 12);
    // diagnostic coverage
    assert(realtime_srt::srt_diagnostic(0) == "ok");
    assert(realtime_srt::srt_diagnostic(1) == "packet_before_rcv_base_dropped");
    assert(realtime_srt::srt_diagnostic(2) == "packet_exceeds_flow_window");
    assert(realtime_srt::srt_diagnostic(3) == "tsbpd_too_late_to_play_dropped");
    assert(realtime_srt::srt_diagnostic(99) == "unknown_srt_error");
    assert(realtime_srt::srt_diagnostic(-1) == "unknown_srt_error");
    print("E2E OK");
}
