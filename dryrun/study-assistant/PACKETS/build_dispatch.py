#!/usr/bin/env python3
"""把 任务包 + 工程约定 + 附件包 拼成一张卡一个可派发文件。

用法（在 PACKETS/ 目录下）：python3 build_dispatch.py T-103 B01
产出：B01-T103.md   = 任务包（要求）→ 工程约定（规则）→ 附件包（只读材料）
派发只用合并文件；packet / 附件包 是装配源，改了要重新拼。
"""
import sys, os
task, batch = sys.argv[1], sys.argv[2]
key = task.replace("-", "")
def rd(name):
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    if not os.path.exists(p): sys.exit("缺文件: " + name)
    return open(p, encoding="utf-8").read().rstrip()
packet = rd(f"{task}.packet.md")
rules = rd("00-工程约定.md")
att = rd(f"{batch}-{key}-附件包.md")
head = (f"<!-- {batch} · {task} 派发文件：自包含，一次复制全文贴给执行 AI。"
        f"由 tools/build_dispatch.py 生成，不要手改；改 packet / 附件包后重新拼。 -->\n\n")
att = att.replace("# " + batch + "-" + key + "-附件包", "## 附件（只读参考，不要修改）", 1)
att = att.replace("> 用法：把本文件全文一次性复制给执行 AI，再贴对应任务包。全部只读，不要修改。\n", "", 1)
body = head + packet + "\n\n\n# 工程约定（项目规则，必读）\n\n" + rules.split("\n", 1)[1].lstrip("\n") + "\n\n\n" + att + "\n"
out = f"{batch}-{key}.md"
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), out), "w", encoding="utf-8").write(body)
print(f"{out}  {len(body.encode())} bytes  {body.count(chr(10))} 行")
