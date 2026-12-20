# k-net-idna

K0415 · 国际化域名 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

IDNA/Punycode (RFC 3492) 国际化域名转 ASCII（xn-- 编码、LDH 规则、单标签 <=63 与总长 <=253 限制）。

## 架构与安装

根门面 [`net_idna.k`](net_idna.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import net_idna;`：

```sh
k add kense-labs/k-net-idna --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](net_idna.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：纯 ASCII、UTF-8 中文/拉丁非 ASCII 标签、首尾连字符、空标签及 63/64 字节边界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
