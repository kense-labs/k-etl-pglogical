import std;
import etl_pglogical from "..";

fn main() {
    var st = etl_pglogical::ReplState { .. };
    assert(etl_pglogical::decode_change(st, 66, 10).ok);
    assert(etl_pglogical::decode_change(st, 73, 11).ok && st.tx_changes == 1);
    let c = etl_pglogical::decode_change(st, 67, 12);
    assert(c.ok && c.committed && c.confirmed_lsn == 12 && !st.in_tx);

    let bad = etl_pglogical::decode_change(st, 73, 15);
    assert(!bad.ok && bad.rc == 2 && st.confirmed_lsn == 12);
    assert(etl_pglogical::pglogical_diagnostic(bad.rc) == "invalid pgoutput transaction state transition");
    print("E2E OK");
}
