# 有限域契约验证

- 实现提交 `fc5aced529192d4203ca6239a034a4ba2e8484e9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Qdrant 向量点集合检索器，计算 2D 整数向量点积相似度，结合 payload 标签过滤与最低分阈值返回最佳点。
- [独立判据及枚举](model.k) 生成 54 个观察值，期望为真的有 18 个，为假的有 36 个。
- 输入边界为维度校验 1..3、top_k 0..2、过滤标签 0..2 与阈值组合共 36 组向量检索。
- 契约文件 SHA-256 为 `043604509b7dc917efd479fe872f6906fa9fb2797e506e59922936492bfaf4f9`。

## 结果

```text
states: 107 generated, 54 distinct, 0 left on queue, depth 2
actions (times enabled): Done=53 Evaluate=53
VERDICT: PASS
states: 109 generated, 55 distinct, 0 left on queue, depth 2
actions (times enabled): Done=54 Evaluate=54
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if dot >= min_score {` 改为 `        if dot > min_score {` 后，第 38 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
