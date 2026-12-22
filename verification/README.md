# 有限域契约验证

- 实现提交 `b3447d2a5ed8bea8682dd09d3a4d9cbb85958747`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为滑动窗口指数退避与崩溃熔断器，记录窗口内崩溃次数，达到上限时熔断停机，否则输出封顶指数退避时延。
- [独立判据及枚举](model.k) 生成 26 个观察值，期望为真的有 20 个，为假的有 6 个。
- 输入边界为上限 1..3 下连续注入窗口内与跨窗口崩溃时刻，核对退避倍增封顶、窗口过期重置与熔断触发边界。
- 契约文件 SHA-256 为 `2d57b0388173de033a0dd38f8c9c603a1521416510861902eb0b89bf606e4ddb`。

## 结果

```text
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if in_window >= pol.max_crashes` 改为 `if in_window > pol.max_crashes` 后，第 2 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
