# 定时表达式设计

## 责任范围

在时间与日历场景中处理时刻与历法选项，仅负责定时表达式，向调用方交付带单位时间值。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/time.md)。

## 技术路径

- 建议采用提取评估。先核对 [kpm/src/domain/schedule.k](https://github.com/kense-labs/kpm/blob/main/src/domain/schedule.k) 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「首版不预设其他规划库为必需依赖」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `next_run` 时的约束为「拒绝超范围日期和单位溢出」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
