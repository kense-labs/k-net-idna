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
    // diagnostic coverage
    assert(net_idna::idna_diagnostic(0) == "ok");
    assert(net_idna::idna_diagnostic(1) == "empty_domain");
    assert(net_idna::idna_diagnostic(2) == "invalid_utf8_or_char");
    assert(net_idna::idna_diagnostic(3) == "label_too_long_or_empty");
    assert(net_idna::idna_diagnostic(4) == "invalid_hyphen_placement");
    assert(net_idna::idna_diagnostic(5) == "domain_too_long");
    assert(net_idna::idna_diagnostic(99) == "unknown_idna_error");
    assert(net_idna::idna_diagnostic(-1) == "unknown_idna_error");
    // edge coverage
    let e3 = net_idna::to_ascii("", keep);
    assert(!e3.ok && e3.rc == 1);
    let e4 = net_idna::to_ascii("a..b", keep);
    assert(!e4.ok && e4.rc == 3);
    let e5 = net_idna::to_ascii("a_b.com", keep);
    assert(!e5.ok && e5.rc == 2);
    let e6 = net_idna::to_ascii("\xff.com", keep);
    assert(!e6.ok && e6.rc == 2);
    let e7 = net_idna::to_ascii("-\xc3\xbc.com", keep);
    assert(!e7.ok && e7.rc == 4);
    var big_dom: u8[>..] = [];
    for k in 5 {
        if k > 0 { big_dom.push(46); }
        for j in 52 { big_dom.push(97); }
    }
    let e8 = net_idna::to_ascii(big_dom[..], keep);
    assert(!e8.ok && e8.rc == 5);
    let r_u3 = net_idna::to_ascii("\xc3\xbc\xe4\xb8\xad.com", out2);
    assert(r_u3.ok && r_u3.punycoded == 1);
    print("E2E OK");
}
