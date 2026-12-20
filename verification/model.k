import std;
import net_idna from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    // Test label lengths 1..66
    for n in 66 {
        var s: u8[>..] = [];
        for j in (n + 1) { s.push(97); }
        var out = str("x");
        let r = net_idna::to_ascii(s[..], out);
        let exp = (n + 1) <= 63;
        let post = if exp { r.rc == 0 && out.len == n + 1 } else { r.rc != 0 && out[..] == "x" };
        law(idx, exp, r.ok, post);
        idx += 1;
    }
    let cases = ["a.b", "m\xc3\xbcnchen.de", "-a.com", "a-.com", "a..b", "a_b.com", ""];
    for ci in 7 {
        var out = str("x");
        let r = net_idna::to_ascii(cases[ci], out);
        let exp = ci < 2;
        let post = if exp { r.rc == 0 && out.len > 0 } else { r.rc != 0 && out[..] == "x" };
        law(idx, exp, r.ok, post);
        idx += 1;
    }
}
