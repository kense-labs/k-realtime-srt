# k-realtime-srt

K0556 · 可靠视频传输 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SRT 可靠低延迟视频流接收控制：校验流控接收窗、检测丢包缺口生成 NAK、对超 TSBPD 延迟阈值的迟到包执行丢弃。

## 架构与安装

根门面 [`realtime_srt.k`](realtime_srt.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import realtime_srt;`：

```sh
k add kense-labs/k-realtime-srt --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](realtime_srt.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：接收基序号、到达包序号、窗口边界与 TSBPD 延迟超限组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
