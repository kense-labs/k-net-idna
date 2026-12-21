namespace net_idna_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn decode_utf8_points(label: const u8[:], pts: i64[64]&, count: i64&) -> bool {
    var i: i64 = 0;
    count = 0;
    while i < label.len {
        if count >= 64 { return false; }
        let b0 = label[i] as i64;
        var cp: i64 = 0;
        if b0 < 128 {
            cp = b0;
            i += 1;
        } else if (b0 & 0xe0) == 0xc0 {
            if i + 1 >= label.len { return false; }
            let b1 = label[i + 1] as i64;
            if (b1 & 0xc0) != 0x80 { return false; }
            cp = ((b0 & 0x1f) << 6) | (b1 & 0x3f);
            if cp < 128 { return false; }
            i += 2;
        } else if (b0 & 0xf0) == 0xe0 {
            if i + 2 >= label.len { return false; }
            let b1 = label[i + 1] as i64;
            let b2 = label[i + 2] as i64;
            if (b1 & 0xc0) != 0x80 || (b2 & 0xc0) != 0x80 { return false; }
            cp = ((b0 & 0x0f) << 12) | ((b1 & 0x3f) << 6) | (b2 & 0x3f);
            if cp < 0x800 || (cp >= 0xd800 && cp <= 0xdfff) { return false; }
            i += 3;
        } else {
            return false;
        }
        pts[(count) & 63] = cp;
        count += 1;
    }
    return count > 0;
}

inline fn digit_to_basic(d: i64) -> u8 {
    if d < 26 { return (97 + d) as u8; }
    return (48 + (d - 26)) as u8;
}

inline fn adapt(delta_in: i64, numpoints: i64, firsttime: bool) -> i64 {
    var d = if firsttime { delta_in / 700 } else { delta_in / 2 };
    d += d / numpoints;
    var k: i64 = 0;
    while d > 455 {
        d = d / 35;
        k += 36;
    }
    return k + (36 * d) / (d + 38);
}

inline fn punycode_encode(pts: const i64[64]&, n_pts: i64, out: u8[>..]&) -> bool {
    out.append("xn--");
    var b: i64 = 0;
    for i in n_pts {
        let cp = pts[(i) & 63];
        if cp < 128 {
            var ch = cp;
            if ch >= 65 && ch <= 90 { ch += 32; }
            out.push(ch as u8);
            b += 1;
        }
    }
    var h = b;
    if b > 0 { out.push(45); } // '-'
    var n:     i64 = 128;
    var delta: i64 = 0;
    var bias:  i64 = 72;
    while h < n_pts {
        var m: i64 = 0x110000;
        for i in n_pts {
            if pts[(i) & 63] >= n && pts[(i) & 63] < m { m = pts[(i) & 63]; }
        }
        delta += (m - n) * (h + 1);
        n = m;
        for i in n_pts {
            var c = pts[(i) & 63];
            if c >= 65 && c <= 90 { c += 32; }
            if c < n {
                delta += 1;
            } else if c == n {
                var q = delta;
                var k: i64 = 36;
                loop {
                    var t = k - bias;
                    if t < 1 { t = 1; }
                    if t > 26 { t = 26; }
                    if q < t { break; }
                    out.push(digit_to_basic(t + ((q - t) % (36 - t))));
                    q = (q - t) / (36 - t);
                    k += 36;
                }
                out.push(digit_to_basic(q));
                bias = adapt(delta, h + 1, h == b);
                delta = 0;
                h += 1;
            }
        }
        delta += 1;
        n += 1;
    }
    return true;
}

inline fn is_ldh_char(b: u8) -> bool {
    return (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 45;
}
