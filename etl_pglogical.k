namespace etl_pglogical;

import std;
import .internal.etl_pglogical_core;

struct ReplState {
    in_tx:         bool = false,
    last_lsn:      i64  = 0,
    confirmed_lsn: i64  = 0,
    tx_changes:    i64  = 0,
}

struct DecodeReply {
    ok:            bool = false,
    rc:            i64  = 0,
    committed:     bool = false,
    confirmed_lsn: i64  = 0,
}

inline fn pglogical_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "non-monotonic replication LSN"; }
    return "invalid pgoutput transaction state transition";
}

inline fn decode_change(st: ReplState&, tag: u8, msg_lsn: i64) -> DecodeReply {
    if msg_lsn <= st.last_lsn {
        return DecodeReply { ok: false, rc: 1, committed: false, confirmed_lsn: st.confirmed_lsn };
    }
    if tag == 66 { // 'B'
        if st.in_tx { return DecodeReply { ok: false, rc: 2, committed: false, confirmed_lsn: st.confirmed_lsn }; }
        st.in_tx = true;
        st.last_lsn = msg_lsn;
        st.tx_changes = 0;
        return DecodeReply { ok: true, rc: 0, committed: false, confirmed_lsn: st.confirmed_lsn };
    }
    if etl_pglogical_core::is_dml(tag) {
        if !st.in_tx { return DecodeReply { ok: false, rc: 2, committed: false, confirmed_lsn: st.confirmed_lsn }; }
        st.last_lsn = msg_lsn;
        st.tx_changes += 1;
        return DecodeReply { ok: true, rc: 0, committed: false, confirmed_lsn: st.confirmed_lsn };
    }
    if tag == 67 { // 'C'
        if !st.in_tx { return DecodeReply { ok: false, rc: 2, committed: false, confirmed_lsn: st.confirmed_lsn }; }
        st.in_tx = false;
        st.last_lsn = msg_lsn;
        st.confirmed_lsn = msg_lsn;
        return DecodeReply { ok: true, rc: 0, committed: true, confirmed_lsn: st.confirmed_lsn };
    }
    return DecodeReply { ok: false, rc: 2, committed: false, confirmed_lsn: st.confirmed_lsn };
}
