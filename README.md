# Dawn to Dusk

[简体中文](README.md) · [English](README.en.md)

**Dawn to Dusk**（中文名「朝夕」）是一款面向 macOS 的原生日程与待办应用。它把有日期的安排放在「日程」，把尚未安排日期的事项放在「清单」，并用桌面浮窗、时间提醒和本地数据保存帮助用户查看当天安排。

支持简体中文和 English，可在「设置 → 外观 → 语言 / Language」即时切换。日程名称和备注保留你输入的内容。

## 功能

- 日程与跨天保留的待办清单
- 在日程页点「编辑日程」，统一新增、删除和调整安排；点「保存修改」一起生效，取消可放弃整次编辑。已完成的单次日程从编辑列表隐藏，历史记录保留
- 每天、工作日或每周重复；支持同一条日程按星期设置不同时间，例如周一 09:00、周二至周五 10:00
- 临时变动先选「预览日期」，再点「仅改 YYYY-MM-DD 这一次」；只改所选日期，后续仍按每周规律执行。也可从日程事项进入「仅这一次」编辑
- 小时和分钟可直接输入，也可点数字右侧的时钟图标打开双列滚轮。范围为 00–23 时、00–59 分；删空按 00 处理，输入时不打断，点「完成」或回车后再排序
- 时长可直接输入 0–1440 分钟，也可一键选「不设、15 分钟、30 分钟、1 小时」；清空或输入 0 表示不设时长。每条编辑卡片右下角直接显示持续时间，折叠详情后仍可见
- 在「设置 → 外观 → 日程显示」开关相邻安排和跨夜间隔；编辑页的间隔预览独立开关
- 「稍后提醒」与「推迟这次安排」分开处理
- 系统本地通知、菜单栏入口、小窗、置顶和多种外观；小窗可独立切换最近安排与固定事项
- 本地 JSON 存储、备份导出与恢复
- 本机捕获、修改和只读查询命令行接口；外部修改可在窗口里撤销
- 重复事项可跳过某一天或暂停一段时间，被跳过的日期显示为「已跳过」，一键恢复
- 可选飞书主日历只读同步；不会向飞书写入

## 安装

打开「终端」，粘贴这一行回车，会同时装好朝夕和配套的[心里有数](https://github.com/daijx-ai/in-the-know)（菜单栏值班台，读朝夕的日程和清单，在那边点完成会同步勾掉朝夕里的那条），装好就是联动的：

```sh
curl -fsSL https://github.com/daijx-ai/in-the-know/releases/latest/download/install.sh | bash
```

只要朝夕：在末尾加 `-s -- --only chaoxi`。也可以到 [Releases](https://github.com/daijx-ai/dawn-to-dusk/releases) 下载 `Dawn-to-Dusk-<版本>.zip`，解压后把 `朝夕.app` 拖进「应用程序」。应用没有经过苹果公证，手动下载的第一次打开会被拦下：到「系统设置 → 隐私与安全性」最下面点「仍要打开」。

想开机自动打开：「设置 → 其他」里打开「登录后打开朝夕」。

## 系统要求

- macOS 15 或更新版本
- Apple 芯片或 Intel（发布包是通用二进制）
- 从源码构建需要 Xcode Command Line Tools

## 构建和运行

```sh
./scripts/build.sh        # 通用二进制；只要本机架构：ARCHS=arm64 ./scripts/build.sh
open build/朝夕.app
./scripts/package.sh      # 打成发布用的 build/Dawn-to-Dusk-<版本>.zip
```

运行检查脚本：

```sh
./scripts/test.sh
```

应用数据保存在 `~/Library/Application Support/Chaoxi/agenda.json`。日程核心功能使用本机数据；飞书同步需要另行安装并登录 `lark-cli`，当前查找路径为 `~/bin/lark-cli`。飞书数据只读主日历，并按应用设置定期刷新。

仓库只包含源码、说明和合成测试数据，不包含个人日程、清单、完成记录、备份或账号凭据。本机数据、导出备份和截图应保留在仓库之外。

## 本机命令行接口

所有入口都通过标准输入接收 JSON，隔离验收时加 `--qa --data-dir <绝对路径>`。完整字段见 `朝夕.app/Contents/MacOS/Chaoxi --help`。

- `--capture`：新增事项。
- `--query`：只读查询，不启动窗口。`{}` 查今天，`{"date":"YYYY-MM-DD"}` 查某天，`{"from":"YYYY-MM-DD","to":"YYYY-MM-DD"}` 一次查最多 31 天。每条结果带 `revision`、`note`、`source`（`ui/hermes/cli/feishu`）、`capture_request_id` 和 `feishu_readonly`，并列出被跳过的重复事项。
- `--change`：修改一条已有事项。`op` 支持 `update`（只改传入字段）、`reschedule_once`（只改这一次）、`complete` / `reopen`、`skip_once`、`pause_range` / `resume`、`delete` 和 `restore`。`target` 三选一：`item_id`、`occurrence_id` 或当初捕获用的 `capture_request_id`。

`--change` 与 `--capture` 使用同一个本机收件队列，由朝夕进程统一写入 `agenda.json`；朝夕未运行时会启动它。同一 `request_id` 重复提交返回 `already_processed`；`if_match` 与当前 `revision` 不一致，或窗口里正在编辑同一条且有未保存草稿时返回 `conflict`；飞书同步来的事项返回 `forbidden`。删除会把完整快照写进回执和变更记录，`restore` 可原样恢复 id、完成记录和重复规则。每次外部修改都记录改前、改后、来源和时间：窗口的「撤销上一步」可撤销最近一次外部修改，「设置 → 其他 → 最近外部改动」可逐条撤销。修改时间、跳过和删除后，本地提醒随之重排或取消。`--change --dry-run` 只读已保存的数据，返回预期的 `before` / `after`，不保存、不排队、不改提醒。回执字段为 `ok`、`status`、`item_exists`、`saved`、`before`、`after`、`request_id`；退出码不代表成功，以回执为准。

Hermes 捕获辅助脚本位于 `Integrations/Hermes/chaoxi-capture/scripts/capture.py`，通过标准输入接收 JSON，并调用 `~/Applications/朝夕.app` 的本机命令行入口；`--change` 子命令用于修改、删除、跳过和恢复。Clawd 桌面宠物桥接仍是本地定制内容，不包含在这个公开仓库中。

## 版本

**1.3.1 (build 19)**

顶部黄色过点提醒条只提醒今天到点的事项；前一天及更早未完成的事项仍留在时间轴上，不再挂在顶部。

### 1.3.0 (build 18)

本版开放本机修改接口 `--change`（修改、删除与恢复、单次改期、完成／恢复、跳过与暂停），`--query` 支持最多 31 天的区间查询并返回 `revision` 等修改所需字段。日程页显示「已跳过」的重复事项并可一键恢复；设置里新增「最近外部改动」，可逐条撤销。

### 1.2.1 (build 15) · Git 标签 `v1.2.1`

1.2.1 优化时长输入与展示：移除小箭头，支持精确分钟输入和常用时长快捷选择，在卡片右下角持续显示时长；时间滚轮入口改为时钟图标。保留 1.2.0 的中英文界面、按星期分别设置时间和单日临时调整。

## 许可

[MIT](LICENSE)。`Resources/Maccy-LICENSE.txt` 是参考并改编的 Maccy 原生材质代码的原许可（同为 MIT）。
