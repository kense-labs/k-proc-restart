# 重启退避历史接口草案

建议导入名为 `proc_restart`。以下为讨论用伪签名，未承诺 K ABI。

```text
evaluate_restart(pol: RestartPolicy&, now_sec: i64, out: RestartDecision&) -> i64
reset_history(pol: RestartPolicy&)
crashes_in_window(pol: RestartPolicy&, now_sec: i64) -> i64
is_tripped(pol: RestartPolicy&, now_sec: i64) -> bool
next_delay_ms(pol: RestartPolicy&, now_sec: i64) -> i64
restart_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为重启退避历史构造最小有效进程描述与事件，调用 evaluate_restart。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
