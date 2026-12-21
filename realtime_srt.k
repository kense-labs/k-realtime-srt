namespace realtime_srt;
import std;
import .internal.realtime_srt_core;

struct SrtReceiver {
    rcv_base:         i64 = 0,
    flow_window:      i64 = 16,
    latency_ms:       i64 = 120,
    nak_count:        i64 = 0,
    dropped_too_late: i64 = 0,
}

struct SrtRecvResult {
    ok:          bool = false,
    rc:          i64  = 0,
    nak_missing: i64  = 0,
    rcv_base:    i64  = 0,
}

inline fn new_receiver(start_seq: i64, flow_window: i64, latency_ms: i64) -> SrtReceiver {
    var fw = if flow_window < 1 { 1 } else { flow_window };
    var lat = if latency_ms < 1 { 1 } else { latency_ms };
    return SrtReceiver { rcv_base: start_seq, flow_window: fw, latency_ms: lat, .. };
}

inline fn srt_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "packet_before_rcv_base_dropped"; }
    if rc == 2 { return "packet_exceeds_flow_window"; }
    if rc == 3 { return "tsbpd_too_late_to_play_dropped"; }
    return "unknown_srt_error";
}

inline fn receive_stream(st: SrtReceiver&, seq: i64, send_ts_ms: i64, now_ms: i64) -> SrtRecvResult {
    if seq < st.rcv_base {
        return SrtRecvResult { ok: false, rc: 1, rcv_base: st.rcv_base, .. };
    }
    if seq >= st.rcv_base + st.flow_window {
        return SrtRecvResult { ok: false, rc: 2, rcv_base: st.rcv_base, .. };
    }
    if now_ms < send_ts_ms || now_ms - send_ts_ms > st.latency_ms {
        st.dropped_too_late += 1;
        return SrtRecvResult { ok: false, rc: 3, rcv_base: st.rcv_base, .. };
    }
    let gap = realtime_srt_core::gap_count(st.rcv_base, seq);
    if gap > 0 {
        st.nak_count += gap;
    } else {
        st.rcv_base += 1;
    }
    return SrtRecvResult { ok: true, rc: 0, nak_missing: gap, rcv_base: st.rcv_base };
}
