#!/usr/bin/env python3
"""把一批任务拼成一个派发文件：任务包 → 工程约定 → 共享参考 → 各任务专属参考。

用法（在 PACKETS/ 目录下）：
    python3 build_dispatch.py <批次> <输出文件名> <任务...>
例： python3 build_dispatch.py B01 BATCH01-给DeepSeek.md T-103 T-105

派发只用生成的合并文件；packet / 工程约定 / 附件包 是装配源，改了要重新拼。
"""
import sys, os, re
here = os.path.dirname(os.path.abspath(__file__))
batch, out, tasks = sys.argv[1], sys.argv[2], sys.argv[3:]

def rd(name):
    p = os.path.join(here, name)
    if not os.path.exists(p): sys.exit("缺文件: " + name)
    return open(p, encoding="utf-8").read()

def attachments(task):
    raw = rd(f"{batch}-{task.replace('-', '')}-附件包.md")
    parts = re.split(r"^=+ FILE: (.+?) =+\s*$", raw, flags=re.M)[1:]
    return [(parts[i].strip(), parts[i + 1].rstrip()) for i in range(0, len(parts), 2)]

atts = {t: attachments(t) for t in tasks}
common = [n for n, _ in atts[tasks[0]] if all(n in dict(atts[t]) for t in tasks)]
body = dict(atts[tasks[0]])
own = {t: [(n, c) for n, c in atts[t] if n not in common] for t in tasks}

L = [f"<!-- {batch} 派发文件：自包含，一次复制全文贴给执行 AI。由 build_dispatch.py 生成，不要手改。 -->\n",
     f"# {batch} · 两个任务：{' → '.join(tasks)}\n",
     "## 0. 先读这里（给执行 AI）\n",
     f"- 本文件共 {len(tasks)} 个任务，按顺序做：{' → '.join(tasks)}。",
     "- 每个任务**单独**回传三样（文件、EVIDENCE、HANDOFF），不要把两个任务合并成一份交接。",
     "- 做完第一个任务先回传，**停下等用户说「继续」**，再做下一个。",
     "- 任务包与参考材料冲突时，以任务包里的「契约勘误」为准。",
     "- 参考代码全部只读；只新增任务包「输出」一节列出的文件。",
     "- 整批预算 16 条消息；用到 13 条还没完成最后一个任务 → 停，交半成品 + 明确 TODO，标 `blocked`。\n"]
n = 1
for t in tasks:
    L += [f"\n---\n\n# 第 {n} 部分 · 任务 {t}\n", rd(f"{t}.packet.md").rstrip() + "\n"]
    n += 1
L += [f"\n---\n\n# 第 {n} 部分 · 工程约定（项目规则，必读）\n", rd("00-工程约定.md").rstrip() + "\n"]
n += 1
L += [f"\n---\n\n# 第 {n} 部分 · 参考代码（全部任务通用，只读）\n"]
for name in common:
    L += [f"\n================ FILE: {name} ================\n\n", body[name] + "\n"]
for t in tasks:
    if not own[t]: continue
    n += 1
    L += [f"\n---\n\n# 第 {n} 部分 · {t} 专属参考（只读）\n"]
    for name, c in own[t]:
        L += [f"\n================ FILE: {name} ================\n\n", c + "\n"]
text = "".join(L)
open(os.path.join(here, out), "w", encoding="utf-8").write(text)
print(f"{out}  {len(text.encode())} bytes  {text.count(chr(10))} 行")
