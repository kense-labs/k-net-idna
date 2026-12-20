# 有限域契约验证

- 实现提交 `3a001db5272eacce3c218b346e10ecf0e1805e28`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为IDNA/Punycode (RFC 3492) 国际化域名转 ASCII（xn-- 编码、LDH 规则、单标签 <=63 与总长 <=253 限制）。
- [独立判据及枚举](model.k) 生成 73 个观察值，期望为真的有 65 个，为假的有 8 个。
- 输入边界为纯 ASCII、UTF-8 中文/拉丁非 ASCII 标签、首尾连字符、空标签及 63/64 字节边界。
- 契约文件 SHA-256 为 `4499c06de38c5befa12deae13089a39cec276fd5761e4a4cddf5e07fec6da65c`。

## 结果

```text
states: 145 generated, 73 distinct, 0 left on queue, depth 2
actions (times enabled): Done=72 Evaluate=72
VERDICT: PASS
states: 147 generated, 74 distinct, 0 left on queue, depth 2
actions (times enabled): Done=73 Evaluate=73
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `label_len > 63` 改为 `label_len > 64` 后，第 63 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
