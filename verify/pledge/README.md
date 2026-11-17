# 扣钱规则的穷举检查（TLA+）

测试只查有人想到的情况；这里把“打卡、补卡、撤回、报备、申诉、过中午、过午夜、周日扣款、结营”所有先后顺序穷举一遍，检查 6 条规则：

| 规则 | 一句话 |
|---|---|
| NeverOverStake | 扣的钱（待扣 + 已扣）永远不超过承诺金 |
| DoneDayNeverPays | 打了卡的那天绝不扣钱 |
| ExcusedDayNeverCharged | 申诉或报备过的那天绝不真扣 |
| AppealLimit | 一期申诉 + 报备最多 2 次，硬核模式 0 次 |
| GraceIsNotMiss | 第二天中午前还能补卡的那天，不进扣款记录 |
| FinishedHasNoPending | 结营后没有挂着的待扣 |

## 对应的代码（index.html）

dayStatus、graceOpen、perMiss、settle、totals、appealsLeft、appealSheet（#sendAppeal）、#excuseToday、#appealPending、#undoDone、#submitDay。
最后一次确认模型和代码一致：2026-11-17，修复 #excuseToday 次数之后的提交。上面这些函数改了，要重新看模型。

## 怎么跑

```sh
# 需要 Java 和 tla2tools.jar（v1.7.4）
java -cp tla2tools.jar tlc2.TLC -workers 1 -config Pledge.cfg Pledge.tla   # 4 天模型，全部规则应通过
```

画状态图：用 pstack 的 /statechart 技能，`--config Mid.cfg --view view.mjs`（3 天模型，图在 500 个状态以内）。

## 2026-11-17 找到并修好的问题

AppealLimit 不成立：“今天报备”按钮只看是不是硬核模式，没看还剩几次。按钮写着“剩 0 次”还能报备，连续报备就一分钱都不扣。
`replay-excuse-limit.js` 在真实页面上复现（本地起站后 `node verify/pledge/replay-excuse-limit.js`）：修复前 4 天报备 4 次、0 扣款；修复后第 3 天起没有报备按钮，漏练照常记待扣。

## 每条规则都证明过能失败

- 去掉“最多扣到承诺金”的封顶 → NeverOverStake 报错。
- 申诉时不把待扣作废 → ExcusedDayNeverCharged 报错。

## 模型没管的

练习日按每天都练；周日扣款简化为“通知满 24 小时后任何时候都可能扣”；没有改计划（下周生效）、没有真钱支付、没有多设备同步。
