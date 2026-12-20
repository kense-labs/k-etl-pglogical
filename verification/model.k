import std;
import etl_pglogical from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let tags: u8[4] = [66, 73, 67, 88];
    var idx: i64 = 0;
    for in_tx in 0..2 {
        for ti in 0..4 {
            for lsn in 4..7 {
                var st = etl_pglogical::ReplState { in_tx: in_tx == 1, last_lsn: 5, confirmed_lsn: 4, tx_changes: 0 };
                let tag = tags[ti];
                let mono = lsn > 5;
                var state_ok = false;
                if ti == 0 { state_ok = in_tx == 0; }
                else if ti == 1 || ti == 2 { state_ok = in_tx == 1; }
                let exp = mono && state_ok;
                let wcomm = exp && ti == 2;
                let wconf = if wcomm { lsn } else { 4 };
                let r = etl_pglogical::decode_change(st, tag, lsn);
                let post = if exp {
                    r.rc == 0 && r.committed == wcomm && st.confirmed_lsn == wconf && st.last_lsn == lsn
                } else {
                    r.rc > 0 && st.confirmed_lsn == 4 && st.last_lsn == 5
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
