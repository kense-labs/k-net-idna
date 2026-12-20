import std;
import net_idna from "..";

fn main() {
    // 01: ASCII folding & RFC 3492 Punycode ("münchen.de" -> "xn--mnchen-3ya.de")
    var out: u8[>..] = [];
    let r1 = net_idna::to_ascii("Example.COM", out);
    assert(r1.ok && r1.labels == 2 && r1.punycoded == 0 && out[..] == "example.com");
    let r2 = net_idna::to_ascii("m\xc3\xbcnchen.de", out);
    assert(r2.ok && r2.punycoded == 1 && out[..] == "xn--mnchen-3ya.de");

    // 02: diagnostics on hyphen, empty label, over-63-octet label
    var keep = str("orig");
    let e1 = net_idna::to_ascii("-bad.com", keep);
    assert(!e1.ok && e1.rc == 4 && net_idna::idna_diagnostic(e1.rc) == "invalid_hyphen_placement" && keep[..] == "orig");
    var long_lbl: u8[>..] = [];
    for i in 64 { long_lbl.push(97); }
    let e2 = net_idna::to_ascii(long_lbl[..], keep);
    assert(!e2.ok && e2.rc == 3 && net_idna::idna_diagnostic(e2.rc) == "label_too_long_or_empty");

    // 03: isolated replay
    var out2: u8[>..] = [];
    let r3 = net_idna::to_ascii("m\xc3\xbcnchen.de", out2);
    assert(r3.ok && out2[..] == "xn--mnchen-3ya.de");
    print("E2E OK");
}
