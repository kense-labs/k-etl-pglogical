# k-etl-pglogical

K0747 · 逻辑复制记录 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

PostgreSQL pgoutput 逻辑复制消息状态机，强制事务必须按 Begin(B)->DML(I/U/D)->Commit(C) 顺序推进并单调更新确认 LSN。

## 架构与安装

根门面 [`etl_pglogical.k`](etl_pglogical.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import etl_pglogical;`：

```sh
k add kense-labs/k-etl-pglogical --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](etl_pglogical.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：事务激活状态 0..1、消息类型 B/I/U/D/C/X 与 LSN 顺序共 36 组逻辑复制解码。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
