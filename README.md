# k-time-cron

K0047 · 定时表达式 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

五字段 UTC 数字 cron，支持列表、范围、通配符及范围和通配符的 1–60 步长，星期日 0 或 7。日和星期都不是单独星号时取并集。查找严格晚于输入秒的下一整分钟，最多一个公历周期，失败保留输出。不含时区、名称和扩展语法。 支持单事件循环驱动的 UTC 定时任务，延迟唤醒合并错过的时段，运行中跳过重叠触发，按计划秒核销完成回执。

## 架构与安装

根门面 [`time_cron.k`](time_cron.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import time_cron;`：

```sh
k add kense-labs/k-time-cron --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](time_cron.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：5 种周期和 3 种非法规则，分别对 41 个跨 Unix 纪元时刻用模运算核对触发秒和失败保留。端到端增加闰日、星期、并集、列表、空规则、无解与时间上界。 对 K3s 默认 12 小时周期穷举五步、四种事件的 1024 条序列，检查重复唤醒、延迟、忙碌和无效完成。未覆盖多线程、时区切换、随机抖动或进程重启。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
