# k-time-cron

K0047 · 定时表达式 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

五字段 UTC 数字 cron，支持列表、范围、通配符及范围和通配符的 1–60 步长，星期日 0 或 7。日和星期都不是单独星号时取并集。查找严格晚于输入秒的下一整分钟，最多一个公历周期，失败保留输出。不含时区、名称和扩展语法。 支持单事件循环驱动的 UTC 定时任务，延迟唤醒合并错过的时段，运行中跳过重叠触发，按计划秒核销完成回执。

## 使用与验证

在消费项目运行 `k add kense-labs/k-time-cron` 和 `k lock`，然后在源码中使用 `import time_cron;`。

[实现](time_cron.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

5 种周期和 3 种非法规则，分别对 41 个跨 Unix 纪元时刻用模运算核对触发秒和失败保留。端到端增加闰日、星期、并集、列表、空规则、无解与时间上界。 对 K3s 默认 12 小时周期穷举五步、四种事件的 1024 条序列，检查重复唤醒、延迟、忙碌和无效完成。未覆盖多线程、时区切换、随机抖动或进程重启。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
