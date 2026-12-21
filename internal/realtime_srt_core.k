namespace realtime_srt_core;
import std;

inline fn gap_count(expected_seq: i64, got_seq: i64) -> i64 {
    return if got_seq > expected_seq { got_seq - expected_seq } else { 0 };
}
