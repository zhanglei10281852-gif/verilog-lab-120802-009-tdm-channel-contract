# 音频 TDM 线上的通道重排与录制交接

串行音频台架保留帧同步、时钟和各槽的电平，同时记录主机侧换表和取数许可。 采集记录为本地合成数据。回放时钟周期为 `host_clk` 20 ns、`bit_clk` 320 ns。

`fs` 为一位宽帧同步，首个数据位在下一位置。各槽高位先发、24 位双补码。`map_write` 更新对应表的 `channel` 到 `source_slot`，`map_commit` 声明整表可启用的最早帧，`map_cancel` 撤回尚未承诺的变更。两处 take 是不同出口。 主机在同一 `map_id` 的首次写入拍以当时已承诺表为继承起点。

## 记录格式

- `live-capture-split`。短帧与生效边界相遇，监听入口正常接收，录音入口暂缓取帧。
- `resync-after-cancel`。取消与异常帧同步交错，位时钟域随后重新复位。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset_host` | 1 |
| `reset_bit` | 1 |
| `fs` | 1 |
| `data` | 1 |
| `map_write` | 1 |
| `map_id` | 4 |
| `channel` | 3 |
| `source_slot` | 3 |
| `map_commit` | 1 |
| `earliest_frame` | 10 |
| `map_cancel` | 1 |
| `live_take` | 1 |
| `capture_take` | 1 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=live-capture-split
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
