# 有限域契约验证

- 实现提交 `6f998ca41ad8f4ec241a1f92f3e1799ba337565b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为五字段 UTC 数字 cron，支持列表、范围、通配符及范围和通配符的 1–60 步长，星期日 0 或 7。日和星期都不是单独星号时取并集。查找严格晚于输入秒的下一整分钟，最多一个公历周期，失败保留输出。不含时区、名称和扩展语法。
- [独立判据及枚举](model.k) 生成 328 个观察值，期望为真的有 205 个，为假的有 123 个。
- 输入边界为5 种周期和 3 种非法规则，分别对 41 个跨 Unix 纪元时刻用模运算核对触发秒和失败保留。端到端增加闰日、星期、并集、列表、空规则、无解与时间上界。
- 契约文件 SHA-256 为 `632d56a587c849c069035e34d60c1f3f6d747ad42c030896b72e33c59c92ebe6`。

## 结果

```text
states: 655 generated, 328 distinct, 0 left on queue, depth 2
actions (times enabled): Done=327 Evaluate=327
VERDICT: PASS
states: 657 generated, 329 distinct, 0 left on queue, depth 2
actions (times enabled): Done=328 Evaluate=328
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `t > after` 改为 `t >= after` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
