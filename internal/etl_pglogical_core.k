namespace etl_pglogical_core;

import std;

// tag: 'B'=66, 'I'=73, 'U'=85, 'D'=68, 'C'=67
inline fn is_dml(tag: u8) -> bool {
    return tag == 73 || tag == 85 || tag == 68;
}
