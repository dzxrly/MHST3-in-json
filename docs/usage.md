# RE User3 JSON 工具

这个项目用于在 RE Engine 游戏的 `.user.3` 数据库文件和 JSON 之间互相转换。核心代码已经整理为可复用的 `pyreuser3` 软件包，方便在不同 RE Engine 游戏或其他项目中直接调用。

> - `readable`：默认导出的只读 JSON 格式（后缀 `.user.3.json`），用于查阅与解析，不可封包。
> - `repack`：可封包的完整实例表 JSON 格式（后缀 `.user.3.pack.json`），顶层声明 `_format: "re_user3_pack_v5"` 与整数 `_version: 5`。
> - `RSZ`：`.user.3` 内嵌的序列化数据块；`_version` 是 `repack` JSON 格式版本，`_layout.rsz_version` 才是原文件 `RSZ` 二进制头的实际版本号。
> - `_layout` / `_usr` / `_rsz`：`repack` 文档中记录原始 `.user.3` 物理容器布局与依赖表的元数据字段。修改数据时须保留 `_layout`、`_usr.header_padding_hex`、`_usr.userdata`、`_usr.info` 和 `_rsz.userdata` 不变；新增或修改非空 `Resource` 路径时，须在 `_usr.resources` 中登记。
> - `_roots` / `_instances` / `ref_instance_id`：`repack` 文档中的根实例编号数组、稠密实例表（含 `"0"` 空槽位）和实例引用标记。
> - `raw` 字段用十六进制字符串保存原始字节。例如，PyREUser3 按模板声明的字节数读取 `C8` 类型的字段，并将原始内容保存在 `raw` 中。
> - `crc?` / `soundId`：`.msg.23.json` 条目中同一数值字段在旧版与 REMSG_Converter 2.0.1 新版导出中的键名。
> - `%USERPROFILE%` / `%ProgramFiles(x86)%`：Windows 环境变量，分别指向当前用户主目录和 32 位程序默认安装目录。

当前能力：

- `.user.3 -> JSON`：按 RE_RSZ 模板解析已解包的二进制数据库原件；默认导出只读 `readable` `.user.3.json`，需要封包时通过 `python -m pyreuser3 export --json-format repack` 或库 API 导出 `.user.3.pack.json`；
- `JSON -> .user.3`：通过 `python -m pyreuser3 pack` 或库 API，将 `repack` 格式 JSON 重新封回 `.user.3`；普通 `readable` `.user.3.json` 为只读格式，不能封包；
- callback 修改流程：找到指定 `.user.3` 后，解析成 `repack` 完整实例表 JSON 传给 callback，由 callback 修改并返回，再自动封包到指定目录；
- 本地 Web UI：`pyreuser3.web` 仅提供 `.user.3` 只读 `readable` 导出页面；根目录 `web.py` 复用它，并在 `/msg` 额外提供 `.msg.23` 原件转 JSON 页面；网页不提供封包功能；
- CLI 批处理：`main.py export`（仅支持 `export`，可省略子命令）支持混合目录或单个 `.user.3` 文件，批量导出只读 `.user.3.json` 并调用 `REMSG_Converter`（2.0.1）子模块转换 `.msg.23`；`repack` 导出与封包仅由 `python -m pyreuser3` 或库 API 提供；
- 导出时请选择解包后的二进制原件。仓库 `MHST3-in-json/natives/` 中的 JSON 仅供查阅。
- Rich 批处理输出：底部固定显示当前进度条，上方滚动输出发现文件、开始处理、成功和失败等日志；
- 可配置 magic：`user_magic` 和 `rsz_magic` 都可通过类参数或命令行参数覆盖，默认保留当前项目使用的值；
- 显式依赖：不会自动寻找 `rsz*.json`、`il2cpp_dump.json` 或 `Enums_Internal.json`，调用方必须明确传入所需文件路径。

## 目录结构

```text
main.py            # 命令行入口：仅 export（可省略子命令），直接调用 pyreuser3 与 msg_converter.py
web.py             # 项目 Web 启动器：直接复用 pyreuser3.web，并额外提供 /msg
msg_converter.py   # .msg.23 转 JSON 的子模块包装
REMSG_Converter/   # .msg.23 转换所需子模块（上游 2.0.1 标签，提交 4289554）
requirements.txt   # 主项目依赖，固定 pyreuser3==0.10.3、chardet==7.8.0、mmh3==5.3.2
```

## 环境与依赖

`REMSG_Converter` 2.0.1 要求 Python 3.14 或更高版本。激活对应环境后，在新克隆的仓库中初始化子模块并安装依赖。

```bash
git submodule update --init --recursive
python -m pip install -r requirements.txt
```

主 `requirements.txt` 已固定 `pyreuser3==0.10.3`、`chardet==7.8.0`、`mmh3==5.3.2`。无需再执行 `pip install -r REMSG_Converter/requirements.txt`，也无需安装子模块 `pyproject.toml` 中声明的构建依赖（如 `pyinstaller`）。

如果只把 `pyreuser3` 当作库导入使用，不需要初始化子模块或安装整仓库依赖，可直接安装 PyREUser3：

```bash
python -m pip install "pyreuser3==0.10.3"
```

单独使用 `pyreuser3` 时仅处理 `.user.3`，不依赖 `REMSG_Converter` 或整仓库固定的 `chardet`、`mmh3`。

运行 `.user.3` 转换时，需要你自己准备并显式传入：

- RE_RSZ 模板 JSON，例如 `rszmhst3.json`。它必须是具体文件路径，不能传目录；
- `il2cpp_dump.json`，由 REFramework 导出；
- 从游戏 pak 中解包得到的 `.user.3` 文件或目录。

## 依赖文件准备

不同游戏需要使用对应游戏生成的 RE_RSZ 模板和 `il2cpp_dump.json`。本项目不再绑定 MHST3，也不会按文件名自动搜索模板。

常见准备流程：

1. 使用 REFramework 的 Object Explorer 导出 `il2cpp_dump.json`。
2. 使用 REFramework `reversing/rsz` 目录下的工具，基于游戏 exe dump 和 `il2cpp_dump.json` 生成该游戏的 `rsz*.json` 模板。
3. 使用 `ree-pak-rs` 或其他 RE Engine pak 工具解包目标游戏资源，得到 `.user.3` 文件。

只要模板、dump 和 `.user.3` 属于同一个游戏版本，`pyreuser3` 就可以按这些显式路径工作。

## 本地 Web 使用

根目录的 `web.py` 是当前项目的 Web 启动器：

```bash
python web.py
```

它提供两个页面：

- <http://127.0.0.1:8765/>：复用 `pyreuser3.web` 的 `.user.3` 解包导出页面；
- <http://127.0.0.1:8765/msg>：根目录脚本额外提供的 `.msg.23` 转 JSON 页面。

只需导出 `.user.3` 时，可以运行 `pyreuser3-web` 或使用下面的模块入口。

```bash
python -m pyreuser3.web
```

默认监听地址是 <http://127.0.0.1:8765/>。网页不会预填或自动使用项目根目录；所有文件和目录路径都需要在页面里点击选择按钮指定。`.user.3` 页面只提供解包导出任务：输入数据目录或单个 `.user.3` 文件，填写 RE_RSZ 模板、JSON 输出目录和 `il2cpp_dump.json`。

`/msg` 页面只转换 `.msg.23`。它可以和 `.user.3` 导出使用同一个输出目录，输出形如 `abc.msg.23.json`，不会清空目录，也不会写入或修改 `Enums_Internal.json`。

网页会把任务提交到本地 JSON API 后在后台线程运行，并在右侧显示任务状态、统计结果和日志。单个任务失败不会影响服务本身，错误会显示在任务日志里。

常用启动参数：

```bash
python web.py --host 127.0.0.1 --port 8765 --max-jobs 50
```

| 参数 | 说明 |
| --- | --- |
| `--host` | 监听主机，默认 `127.0.0.1` |
| `--port` | 监听端口，默认 `8765` |
| `--max-jobs` | 内存中保留的任务数量，默认 `50` |

混合输出目录可以同时包含：

```text
xxx.user.3.json
xxx.msg.23.json
Enums_Internal.json
```

网页只导出供查阅的 `.user.3.json`。如需封包，请按下文的命令从原始 `.user.3` 导出 `repack` 文件。

因为 `.user.3` 页面直接加载 Vue 3 和 TypeScript CDN，浏览器需要能访问这些 CDN；后端转换任务仍然只访问本机文件。`/msg` 页面使用内嵌脚本，不依赖额外前端库。

外部 Python 代码也可以直接调用库内入口并修改端口：

```python
from pyreuser3.web import WebSettings, run_server

run_server(WebSettings(port=9000))
```

## 命令行使用

根目录 `main.py` 仅支持 `export`，可省略子命令名。输入可以是单个 `.user.3`（含 `.user.3.*`）原件，也可以是目录。目录模式会先转换 `.msg.23`，随后导出只读的 `.user.3.json`。应用排除规则后，目录中仍需至少有一个 `.user.3` 原件。只转换消息时，请使用 `web.py` 的 [消息页面](http://127.0.0.1:8765/msg)。

`repack` 导出和封包使用已安装包的 CLI：

- `python -m pyreuser3 export --json-format repack`：从原始 `.user.3` 导出可封包的 `.user.3.pack.json`（默认 `--json-format` 为 `readable`）；
- `python -m pyreuser3 pack`：将 `repack` 格式 JSON 封回 `.user.3`。

### 导出 `.user.3` 为 JSON

通过仓库入口导出只读 `.user.3.json` 和 `.msg.23.json`：

```bash
python main.py export ^
  -i <解包后的数据根目录> ^
  -s <RE_RSZ模板.json> ^
  -o <JSON输出目录> ^
  -p <il2cpp_dump.json>
```

旧写法也可继续使用：

```bash
python main.py -i <解包后的数据根目录> -s <RE_RSZ模板.json> -o <JSON输出目录> -p <il2cpp_dump.json>
```

参数说明：

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `-i`, `--input-dir` | 是 | 输入单个 `.user.3` 或 `.user.3.*` 文件，或指定目录递归查找这两类文件和 `.msg.23` |
| `-s`, `--schema-path` | 是 | RE_RSZ 模板 JSON 文件路径，必须指向具体文件 |
| `-o`, `--output-dir` | 是 | JSON 输出根目录，目录结构会按输入相对路径保留 |
| `-p`, `--il2cpp-dump-path` | 是 | `il2cpp_dump.json` 路径，用于在输出目录生成 `Enums_Internal.json`，并辅助推断枚举上下文 |
| `-d`, `--tree-depth` | 否 | 对象树展开深度，默认 `auto`，也可以传非负整数 |
| `-x`, `--exclude-regex` | 否 | 排除路径的正则，可重复传多次，匹配相对路径 |
| `--user-magic` | 否 | USR 文件 magic，支持十进制或 `0x` 十六进制，默认 `0x00525355` |
| `--rsz-magic` | 否 | RSZ 块 magic，支持十进制或 `0x` 十六进制，默认 `0x005A5352` |

示例：

```bash
python main.py export ^
  -i "D:/game_dump/natives" ^
  -s "D:/schema/rsz_example.json" ^
  -o "D:/json_out" ^
  -p "D:/game/il2cpp_dump.json" ^
  -x "(^|/)Voxel(/|$)"
```

导出结果：

- `abc.user.3 -> abc.user.3.json`（只读 `readable` 格式，不可封包）
- `abc.msg.23 -> abc.msg.23.json`
- 输出目录会保留输入目录的相对路径。

> `NaN` 表示非数值，`Infinity` 和 `-Infinity` 分别表示正无穷和负无穷。

`main.py` 和 `web.py` 直接调用上游 `pyreuser3` 导出 `.user.3`。遇到这些非有限浮点数时，浮点与向量字段保留为 `{"raw": "<十六进制字节>", "type": "<字段类型>"}`，不再写成 `"NaN"` 等 JSON 字符串，且序列化时启用 `allow_nan=False`。封包时数值型 `NaN` 和无穷大会报错，非有限分量必须保留 `raw` 字节。

直接导出时，枚举表写入所选输出目录。仓库的 [convert.bat](../convert.bat) 依次接受三个可选参数。

1. 输入目录：默认 `%USERPROFILE%\Downloads\MHST3\natives`
2. dump 文件：默认 `%ProgramFiles(x86)%\Steam\steamapps\common\MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION\il2cpp_dump.json`
3. 包输出根：默认脚本旁的 `MHST3-in-json`

批处理使用脚本所在目录的 `rszmhst3.json`，跳过 `Voxel` 目录，将数据写入 `<包输出根>\natives\`。转换全部成功后，脚本把枚举表移到 `<包输出根>\Enums_Internal.json`。任一文件转换失败时，`main.py` 返回非零退出码，包根目录原有的枚举表保持不变。要包含 `Voxel`，请直接运行 `main.py export` 并省略 `-x`。

```bat
convert.bat
convert.bat "D:\game_dump\natives" "D:\game\il2cpp_dump.json" "D:\out\MHST3-in-json"
```

需要后续修改并封回时，请从原始 `.user.3`（支持 `*.user.3` 及 `*.user.3.*`）单独导出 `repack` JSON 到独立目录：

```bash
python -m pyreuser3 export --json-format repack ^
  -i <原始.user.3文件或目录> ^
  -s <RE_RSZ模板.json> ^
  -p <il2cpp_dump.json> ^
  -o <repack输出目录>
```

该命令同样支持 `-d`、`-x`、`--user-magic` 和 `--rsz-magic`，会生成 `abc.user.3 -> abc.user.3.pack.json`（保留相对路径），并在输出目录写入 `Enums_Internal.json`。

### 将 JSON 封回 `.user.3`

请使用与 `repack` 导出相同的 RE_RSZ 模板，并将 `-o` 指向独立输出目录（避免覆盖原件）：

```bash
python -m pyreuser3 pack ^
  -j <repack输出目录或.user.3.pack.json> ^
  -s <RE_RSZ模板.json> ^
  -o <user3输出目录>
```

带枚举名反查和经校验原生结构编码的写法：

```bash
python -m pyreuser3 pack ^
  -j "D:/repack_out" ^
  -s "D:/schema/rsz_example.json" ^
  -o "D:/mod_natives" ^
  -p "D:/game/il2cpp_dump.json"
```

参数说明：

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `-j`, `--input-json` | 是 | 单个 `repack` JSON 文件或包含 `repack` 文档的目录（只读 `readable` `.user.3.json` 会被跳过或报错） |
| `-s`, `--schema-path` | 是 | 与导出时一致的 RE_RSZ 模板 JSON 文件路径 |
| `-o`, `--output-dir` | 是 | 封包后的 `.user.3` 独立输出根目录 |
| `-p`, `--il2cpp-dump-path` | 否 | 用于枚举成员名反查和经校验的原生结构编码；不传时仍可封包数值型枚举与原始 `raw` 负载 |
| `-x`, `--exclude-regex` | 否 | 排除 JSON 路径的正则，可重复传多次 |
| `--user-magic` | 否 | 写入 `.user.3` 文件头的 magic，默认 `0x00525355` |
| `--rsz-magic` | 否 | 写入 RSZ 块头的 magic，默认 `0x005A5352` |

输出命名规则：

- `xxx.user.3.pack.json -> xxx.user.3`
- `xxx.user.3.*.pack.json -> xxx.user.3.*`
- 其他顶层 `_format` 匹配 `re_user3_pack_v[0-9]+` 的候选文件：`xxx.user.3.json -> xxx.user.3`、`xxx.user.3.*.json -> xxx.user.3.*`、`xxx.json -> xxx.user.3`（目录扫描只按文件名或版本化标记选取，实际封包时另行校验第 5 版）
- 输入目录会保持相对目录结构输出。

## 作为库调用

最推荐使用 `REUser3Converter`。它封装了导出、解析、封包和 callback 修改流程。

```python
from pyreuser3 import REUser3Converter

converter = REUser3Converter(
    schema_path="D:/schema/rsz_example.json",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
    tree_depth="auto",
    user_magic=0x00525355,
    rsz_magic=0x005A5352,
)
```

构造参数：

| 参数 | 说明 |
| --- | --- |
| `schema_path` | 必填，RE_RSZ 模板 JSON 文件路径 |
| `il2cpp_dump_path` | 导出、解析、callback 修改时必填；封包时可选，但建议传入 |
| `tree_depth` | 解析对象树深度，默认 `auto` |
| `user_magic` | 仅限关键字参数；`.user.3` 文件头 magic，默认 `0x00525355` |
| `rsz_magic` | 仅限关键字参数；RSZ 块 magic，默认 `0x005A5352` |

### 单文件和目录转换

```python
# 单文件只读导出（默认 readable，不可封包）
converter.export_file(
    user3_path="D:/game_dump/OtomonData.user.3",
    json_path="D:/json_out/OtomonData.user.3.json",
)

# 单文件可封包导出（必须显式指定 repack）
converter.export_file(
    user3_path="D:/game_dump/OtomonData.user.3",
    json_path="D:/repack_out/OtomonData.user.3.pack.json",
    json_format="repack",
)

# 单文件封包（输入必须是 repack JSON）
converter.pack_file(
    json_path="D:/repack_out/OtomonData.user.3.pack.json",
    user3_path="D:/mod_natives/OtomonData.user.3",
)

# 批量只读导出
export_stats = converter.export_directory(
    user3_root="D:/game_dump/natives",
    output_root="D:/json_out",
    exclude_regexes=[r"(^|/)Voxel(/|$)"],
)

# 批量可封包导出
repack_export_stats = converter.export_directory(
    user3_root="D:/game_dump/natives",
    output_root="D:/repack_out",
    exclude_regexes=[r"(^|/)Voxel(/|$)"],
    json_format="repack",
)

# 批量封包（仅处理 repack 文档）
pack_stats = converter.pack_directory(
    json_root="D:/repack_out",
    output_root="D:/mod_natives",
)
```

返回值：

- `export_file()`、`pack_file()` 返回输出文件路径；
- `export_directory()`、`pack_directory()` 返回统计字典，例如 `{"total": 10, "success": 10, "failed": 0}`。

### 直接解析或直接得到二进制

```python
# 只读解析（readable，浮点数默认四舍五入到 4 位，不可传给 pack()）
readable_data = converter.parse_file(
    user3_path="D:/game_dump/OtomonData.user.3",
    round_floats=True,
)

# 可封包解析（repack 完整实例表，不对浮点数做四舍五入）
data = converter.parse_pack_file(user3_path="D:/game_dump/OtomonData.user.3")
root = data["_instances"][str(data["_roots"][0])]["fields"]
# 按实际导出的字段名修改 root（示例省略具体字段）
binary = converter.pack(data=data)
```

也可通过 `converter.user3_to_json(user3_path=..., json_format="repack",)` 在内存中按格式选择返回 `readable` 或 `repack` 结构；`round_floats` 仅对 `readable` 生效。

`repack` 完整实例表格式以 `_instances` 为真实数据源，`ref_instance_id` 表示跳转到对应的 `_instances` 编号（`-1` 为原文件空引用哨兵）。修改非根实例时，请从导出的 `_instances` 或 `ref_instance_id` 中确认具体编号。

### callback 修改并自动封回

`patch_file()` 会执行：

1. 读取 `.user.3`；
2. 解析为 `repack` 完整实例表 JSON；
3. 调用你的 callback；
4. 将 callback 返回的 JSON，或原地修改后的 JSON，封回 `.user.3`；
5. 写入指定输出路径。

callback 可以接收一个参数：

```python
def edit(data):
    root = data["_instances"][str(data["_roots"][0])]["fields"]
    root["_Value"] = 100
    return data
```

也可以接收两个参数，第二个参数是源文件路径：

```python
from pathlib import Path
from pyreuser3 import REUser3Converter

converter = REUser3Converter(
    schema_path="D:/schema/rsz_example.json",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
)

def edit_basic_param(data, source_path: Path):
    root = data["_instances"][str(data["_roots"][0])]["fields"]
    root["_BodyScale"] = 1.0
    return data

converter.patch_file(
    user3_path="D:/game_dump/natives/STM/GameDesign/Otomon/Ot0160/XX/CommonData/Ot0160_BasicParam.user.3",
    output_path="D:/mod_natives/STM/GameDesign/Otomon/Ot0160/XX/CommonData/Ot0160_BasicParam.user.3",
    callback=edit_basic_param,
)
```

如果 callback 原地修改 `data`，可以返回 `None`：

```python
def edit_in_place(data, source_path):
    root = data["_instances"][str(data["_roots"][0])]["fields"]
    root["_Flag"] = True
    # 返回 None 表示使用原地修改后的 data
```

### 批量 callback 修改

`patch_directory()` 会递归扫描 `.user.3`，用正则筛选相对路径，并把处理后的文件写入输出根目录下的对应相对位置。

```python
stats = converter.patch_directory(
    user3_root="D:/game_dump/natives",
    output_root="D:/mod_natives",
    include_regexes=[r"(^|/)Ot0160_BasicParam\.user\.3$"],
    exclude_regexes=[r"(^|/)Backup(/|$)"],
    callback=edit_basic_param,
)

print(stats)
# {"total": 1, "success": 1, "failed": 0, "skipped": 1200}
```

`include_regexes` 和 `exclude_regexes` 都匹配相对路径，并统一使用 `/` 作为路径分隔符。

## 底层类

如果你需要更细的控制，也可以直接使用底层类：

```python
from pyreuser3 import User3Exporter, User3Packer

exporter = User3Exporter(
    user3_root="D:/game_dump/natives",
    schema_path="D:/schema/rsz_example.json",
    output_root="D:/repack_out",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
    json_format="repack",
)
exporter.run()

packer = User3Packer(
    schema_path="D:/schema/rsz_example.json",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
    output_root="D:/mod_natives",
)
packer.pack_directory(
    json_root="D:/repack_out",
    output_root="D:/mod_natives",
)
```

`User3Exporter` 和 `User3Packer` 均使用 `schema_path` 传入具体的 schema JSON 文件路径；`schema_dir` 已移除。此外，`REUser3Converter` 的 `user_magic`、`rsz_magic` 为仅限关键字参数。

## JSON 格式约定

`readable`（默认导出的只读 `.user.3.json`）顶层通常是一个数组，每个元素是一个“类名包裹对象”，仅供阅读分析，不能传给封包器：

```json
[
  {
    "app.user_data.SomeClass": {
      "_SomeField": 123,
      "_SomeArray": [1, 2, 3]
    }
  }
]
```

> - `_source`：导出时记录源文件、magic、模板路径和各表计数的来源信息。
> - `_unsupported`：记录当前写入器无法无损重建的原文件段；非空时封包会直接失败。
> - `_warnings`：记录实验性布局、未解析实例或大定宽数组原始负载等提醒。
> - `Bitset` 是位集合。`readable` 用 `_BitIndices` 列出置位的索引，`repack` 用 `_Value` 保存原始整数数组。
> - `_raw_array_count` 和 `_raw_array_hex` 分别保存超过 1,000,000 个元素的定宽数组的元素数和原始字节。字节范围从首元素到末元素，包含元素间的填充。`Bitset` 的 `_Value` 仍保留为数组。
> - `RGBA` 指红、绿、蓝和透明度四个通道，每个分量均为 0 到 255 的整数。

封包器仅接受 `repack` 完整实例表格式，不接受 `readable` 的顶层数组、类名包裹节点或内嵌对象。顶层关键字段如下（请始终从原始 `.user.3` 导出后在原文件上修改，不要手写完整文档）：

- `_format: "re_user3_pack_v5"` 与整数 `_version: 5`：`repack` 文档格式与版本标识，与 `_layout.rsz_version`（原文件 `RSZ` 头的实际数值版本，如现代游戏的 `16`）相互独立；旧版或缺失该标识的文档无法封包，请从原始 `.user.3` 重新导出并用匹配的 `il2cpp_dump.json` 刷新 `Enums_Internal.json`，不要只改动版本号标记。
- `_layout`（`usr`、`rsz_header`、`rsz_version`、`rsz_reserved`）、`_usr`（`header_padding_hex`、`resources`、`userdata`、`info`）与 `_rsz`（`userdata`）：物理容器与依赖表元数据。封包时会严格校验：除在 `_usr.resources` 中登记新增或修改的非空 `Resource` 路径外，其余字段须原样保留。实验性 `usr_h28_abs_utf16z_experimental` 和 `rsz_v3_legacy` 布局仅可读，禁止封包。
- `_source`：来源信息；`_roots`：根实例编号数组；`_instances`：从 `"0"`（null 槽位）开始的稠密实例表。
- `_unsupported`：非空时封包会拒绝写入；`_warnings`：提示实验性布局、未解析实例或保留为 `_raw_array_count` / `_raw_array_hex` 的大定宽数组。

PyREUser3 0.10.3 的重要 JSON 差异与修改规则（复现当前 MHST3 数据请使用仓库模板 `rszmhst3.json` 与同版 `il2cpp_dump.json`）：

- **字符串与 `Resource`**：`String`、`Resource`、`RuntimeType` 在零长时导出为 `""`（`readable`）或 `null`（`repack`），单个终止符导出为 `""`；`C8` 保持 `raw`。所有非空 `Resource` 字段值（含数组与嵌套结构）都必须出现在 `_usr.resources` 中，否则封包会报错。
- **数值与非有限浮点**：`Color` 为 4 个 `RGBA` 整数，`Position` 为 3 个 double，`Vec2`/`Vec3` 为 4 个 float；非有限分量保留为 `{"raw": "<hex>", "type": "<字段类型>"}`，封包拒绝数值型 `NaN`/无穷大（且仅在包含非有限分量时接受 `raw` 字节）。
- **重名字段、`v5` 键名与 `index`**：`v5` `repack` 字段键依据当前使用的模板决定（可能包含完整嵌套前缀，或在重名时使用 `#1`、`#2` 等编号后缀，以实际导出为准），且要求编号键完整、不得保留无编号别名；若切换了字段名已变更的模板，请从原始 `.user.3` 重新导出受影响的 JSON。`readable` 在 dump 元数据校验通过时还原嵌套路径，否则保留平铺键（含 `#` 编号）。真实的 `index` 字段会保留。
- 本版的 9 份导航文件在 `via.navigation.MapAttributeHandle` 下以 `MapAttributeResourceHandle` 保存资源路径。旧模板将该字段解析为字符串 `v0`。路径值相同，新模板将其识别为 `Resource`。
- 在 [WindManagerSetting.user.3.json](../MHST3-in-json/natives/STM/System/SystemSetting/WindManagerSetting.user.3.json) 中，`WindAnimationChain` 下的 `via.AnimationCurve3D` 已从 `v0` 到 `v8` 的原始字节改为具名字段。三个轴的 `XKeys`、`YKeys`、`ZKeys` 各有两个关键帧，时间为 0 和 100。`MinValue`、`MaxValue`、`LoopStartTime`、`LoopEndTime`、`LoopCount` 和 `LoopWrapNo` 分别保留取值范围和循环设置。
- **对象引用**：`readable` 将空引用 `0` 与 `-1` 导出为 `null`；`repack` 原样保留 `{"ref_instance_id": 0}` 或 `{"ref_instance_id": -1}`。封包接受 `{"ref_instance_id": <整数>}`（禁止额外键或内嵌对象，仅允许已知实例编号或 `-1`）以及 `null`（按 `0` 写入）。
- **枚举与 `Bitset`**。枚举按声明的位宽和符号处理，未声明的枚举保留原始整数。普通枚举字段支持整数、`"0x10"` 数字字符串和 `"[16] MemberName"` 标签。传入 `il2cpp_dump_path` 后还支持成员名，位掩码枚举可使用成员列表。`Bitset` 不接受枚举标签。
- **曲线与结构**：经校验的 `via.KeyFrame`（标量与数组）导出为对象，匹配 `via.AnimationCurve` / `via.AnimationCurve3D` 的 `LoopCount` 导出为 `{"Count": ..., "High16": ...}`，缺少有效元数据或布局不匹配时保留 `raw`。对声明 `size=1` 的 `Struct` 占位宽度字段，无法确认字节宽度时会报错；空 `Struct` 数组仍支持。
- **缺失与未知字段**：缺失字段按类型写入默认值（无已知表示时会报错）；封包器会拒绝会被静默忽略的未知字段，并校验 `_roots` 与所有 `ref_instance_id`。

## magic 配置

默认 magic 定义在 `pyreuser3.core`：

```python
USR_MAGIC = 0x00525355
RSZ_MAGIC = 0x005A5352
```

如果目标游戏或文件版本不同，可以在命令行覆盖：

```bash
python main.py export -i <输入> -s <模板.json> -o <输出> -p <il2cpp_dump.json> --user-magic 0x00525355 --rsz-magic 0x005A5352

python -m pyreuser3 export --json-format repack -i <输入> -s <模板.json> -p <il2cpp_dump.json> -o <repack输出> --user-magic 0x00525355 --rsz-magic 0x005A5352

python -m pyreuser3 pack -j <repack JSON> -s <模板.json> -o <输出> --user-magic 0x00525355 --rsz-magic 0x005A5352
```

也可以在库调用时覆盖：

```python
converter = REUser3Converter(
    schema_path="D:/schema/rsz_example.json",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
    user_magic=0x00525355,
    rsz_magic=0x005A5352,
)
```

## `.msg.23` 说明

`pyreuser3` 的核心导出/封包类只处理 `.user.3`。`.msg.23` 的转换由根目录的 `msg_converter.py` 调用 `REMSG_Converter` 子模块（上游 `2.0.1` 标签，提交 `4289554`；其 `pyproject.toml` 声明 Python `>=3.14`）完成。

只有使用 `main.py export` 或根目录 `web.py` 的 `/msg` 页面时，程序才会扫描并转换 `.msg.23`。`pyreuser3.web` 库内入口和 `pyreuser3` 的核心转换类都不会触发 `.msg.23` 逻辑，也不需要依赖 `REMSG_Converter`。

仓库现有 `.msg.23.json` 样本（例如 `CommonEgg.msg.23.json`）中的条目字段键仍为 `crc?`，尚未用新版重新导出迁移。后续使用 REMSG_Converter 2.0.1 导出时，同一字段值会写入为 `soundId`。

## 常见问题

### 为什么传目录给 `-s` 会报错？

新的逻辑要求所有依赖文件都由调用方显式提供，因此 `-s`/`--schema-path`（Python 中为 `schema_path`）必须是具体的 RE_RSZ 模板 JSON 文件，不能传目录。旧的 `--schema-dir` 与 `schema_dir` 参数已移除。

### 封包时一定要传 `il2cpp_dump.json` 吗？

不一定。封包器可以只根据 JSON 中的数值或原始 `raw` 负载写回字段。但如果 JSON 中使用了枚举成员名，或需要经校验的原生结构编码，建议传 `-p/--il2cpp-dump-path`。

### 批量封包目录会扫描哪些 JSON 文件？

`User3Packer.pack_directory()` 会选取 `*.user.3.pack.json` 和 `*.user.3.*.pack.json`，也会选取顶层 `_format` 匹配 `re_user3_pack_v[0-9]+` 的其他 JSON 文件。普通只读文件会被跳过。

封包器随后逐个检查文档格式、版本和实例表。旧版封包文档也可能被选中，但只有符合第 5 版格式的文档才能封回。请从原件重新导出旧版文档，再迁移修改。

### 这个库能兼容所有 RE Engine 游戏吗？

它的目标是尽量通用，但前提是你提供的 RE_RSZ 模板、`il2cpp_dump.json` 和 `.user.3` 来自同一个游戏版本。不同游戏的 RSZ 类型、字段布局和 magic 可能不同，需要用对应游戏生成的依赖文件，并在必要时覆盖 magic。

