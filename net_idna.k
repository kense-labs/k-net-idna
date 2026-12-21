namespace net_idna;
import std;
import .internal.net_idna_core;

struct IdnaResult {
    ok:        bool = false,
    rc:        i64  = 0,
    labels:    i64  = 0,
    punycoded: i64  = 0,
    out_len:   i64  = 0,
}

inline fn idna_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty_domain"; }
    if rc == 2 { return "invalid_utf8_or_char"; }
    if rc == 3 { return "label_too_long_or_empty"; }
    if rc == 4 { return "invalid_hyphen_placement"; }
    if rc == 5 { return "domain_too_long"; }
    return "unknown_idna_error";
}

fn to_ascii(domain: const u8[:], out: u8[>..]&) -> IdnaResult {
    if domain.len == 0 {
        return IdnaResult { ok: false, rc: 1, .. };
    }
    var tmp:    u8[>..] = [];
    var labels: i64     = 0;
    var puny:   i64     = 0;
    var start:  i64     = 0;

    for i in 0..domain.len + 1 {
        if i == domain.len || domain[i] == 46 {
            let lbl = net_idna_core::_k_sub(domain[..], start, i);
            if lbl.len == 0 {
                return IdnaResult { ok: false, rc: 3, .. };
            }
            var has_non_ascii = false;
            for j in lbl.len {
                if lbl[j] >= 128 { has_non_ascii = true; }
            }
            var enc: u8[>..] = [];
            if !has_non_ascii {
                if lbl[0] == 45 || lbl[lbl.len - 1] == 45 {
                    return IdnaResult { ok: false, rc: 4, .. };
                }
                for j in lbl.len {
                    var c = lbl[j];
                    if !net_idna_core::is_ldh_char(c) {
                        return IdnaResult { ok: false, rc: 2, .. };
                    }
                    if c >= 65 && c <= 90 { c += 32; }
                    enc.push(c);
                }
            } else {
                var pts:   i64[64] = [0; 64];
                var n_pts: i64     = 0;
                if !net_idna_core::decode_utf8_points(lbl, pts, n_pts) {
                    return IdnaResult { ok: false, rc: 2, .. };
                }
                if pts[0] == 45 || pts[(n_pts - 1) & 63] == 45 {
                    return IdnaResult { ok: false, rc: 4, .. };
                }
                net_idna_core::punycode_encode(pts, n_pts, enc);
                puny += 1;
            }
            let label_len = enc.len;
            if label_len > 63 {
                return IdnaResult { ok: false, rc: 3, .. };
            }
            if labels > 0 { tmp.push(46); }
            tmp.append(enc[..]);
            labels += 1;
            start = i + 1;
        }
    }
    if tmp.len > 253 {
        return IdnaResult { ok: false, rc: 5, .. };
    }
    out.clear();
    out.append(tmp[..]);
    return IdnaResult { ok: true, rc: 0, labels: labels, punycoded: puny, out_len: out.len };
}
