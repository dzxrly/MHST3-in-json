# RE User3 JSON 工具

本仓库提供《怪物猎人物语 3》的游戏数据和导出工具。`main.py` 和 `web.py` 将 `.user.3` 与 `.msg.23` 导出为 JSON。需要修改并封回 `.user.3` 时，请使用 PyREUser3 0.10.1 或更高版本提供的命令行工具或 Python 接口。

<div align="center">
<a href="https://github.com/dzxrly/PyREUser3">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/dzxrly/PyREUser3/branding/powered-by-pyreuser3-simple-dark.svg">
    <img alt="Powered by PyREUser3" src="https://raw.githubusercontent.com/dzxrly/PyREUser3/branding/powered-by-pyreuser3-simple-light.svg">
  </picture>
</a>
</div>

> `readable` 是供查阅和分析的只读格式，默认文件名以 `.user.3.json` 结尾。
>
> `repack` 保留封包所需的完整实例表和布局信息，默认文件名以 `.user.3.pack.json` 结尾。

## 文档导航

- [从 0 开始准备模板并导出数据](./docs/tutorial.md)：保留原有逆向、dump、RE_RSZ 模板生成、pak 解包教程，并把最终执行仓库代码的部分更新为新的命令行和库调用方式。
- [通用使用手册](./docs/usage.md)：集中说明 `pyreuser3` 软件包结构、Web 入口、`main.py export` 与 `python -m pyreuser3` 命令（含 `export --json-format repack`、`pack`）、`REUser3Converter` API、callback 修改流程、JSON 格式约定和 magic 配置。

## 当前能力

- 结合 RE_RSZ 模板和 `il2cpp_dump.json` 解析 `.user.3`，导出游戏数据和枚举表。
- 支持使用 PyREUser3 将 `repack` 格式的 JSON 封回 `.user.3`。
- callback 修改流程：将指定 `.user.3` 解析为 `repack` 完整实例表 JSON，交给用户函数修改，再自动封包输出。
- 通用化参数：模板、`il2cpp_dump.json`、magic 均由调用方显式传入或配置。
- `.msg.23` 批量导出：通过 `main.py export` 调用 `REMSG_Converter` 子模块完成。
- 本地 Web UI：`web.py` 复用 `pyreuser3.web` 提供 `.user.3` 只读 `readable` 导出页面，并在根脚本中额外提供 `.msg.23` 转 JSON 页面；网页不提供封包功能。
- Rich 批处理输出：底部固定显示当前进度条，上方滚动输出文件级执行日志。

## 快速开始

需要 Python 3.9 或更高版本。

```bash
conda activate rersz
pip install -r requirements.txt
pip install -r REMSG_Converter/requirements.txt
```

如果只在其他项目中导入 `pyreuser3` 库，不需要安装整仓库依赖，可直接安装 PyREUser3：

```bash
pip install "pyreuser3>=0.10.1"
```

启动本地网页：

```bash
python web.py
```

也可以直接启动库内入口；这个入口只包含 `.user.3` 解包导出 Web 功能：

```bash
python -m pyreuser3.web
```

默认地址为 <http://127.0.0.1:8765/>。网页不会预填或自动使用项目根目录；所有文件和目录路径都需要在页面里点击选择按钮指定。
端口可通过 `python web.py --port 9000` 修改；如果只需要库内 `.user.3` 解包导出 Web 入口，也可在外部代码中调用 `run_server(WebSettings(port=9000))`。
根目录 `web.py` 还提供 `.msg.23` 转换页面：<http://127.0.0.1:8765/msg>。它可以和 `.user.3` 导出使用同一个输出目录，不会清空输出目录，只会写入或覆盖对应的 `.msg.23.json` 文件。

命令行导出只读 `.user.3.json` 和 `.msg.23.json`（`main.py` 仅支持 `export`，且可省略 `export` 子命令）：

```bash
python main.py export -i <解包后的数据根目录> -s <RE_RSZ模板.json> -o <JSON输出目录> -p <il2cpp_dump.json>
```

封包需先从原始 `.user.3` 专门导出 `repack` 格式（`.user.3.pack.json`），再使用相同模板和独立输出目录封回 `.user.3`：

```bash
python -m pyreuser3 export --json-format repack -i <原始.user.3文件或目录> -s <RE_RSZ模板.json> -p <il2cpp_dump.json> -o <repack输出目录>
python -m pyreuser3 pack -j <repack输出目录或.user.3.pack.json> -s <RE_RSZ模板.json> -o <user3输出目录> -p <il2cpp_dump.json>
```

作为库调用：

```python
from pyreuser3 import REUser3Converter

converter = REUser3Converter(
    schema_path="D:/schema/rsz_example.json",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
)

# 只读展示用（默认 readable，不可封包）
converter.export_file(
    user3_path="input/OtomonData.user.3",
    json_path="json/OtomonData.user.3.json",
)

# 从原件另行导出可封包的数据
converter.export_file(
    user3_path="input/OtomonData.user.3",
    json_path="repack/OtomonData.user.3.pack.json",
    json_format="repack",
)
converter.pack_file(
    json_path="repack/OtomonData.user.3.pack.json",
    user3_path="mod/OtomonData.user.3",
)
```

PyREUser3 0.10.1 使用第 4 版封包格式。已有旧版封包文件时，请从原始 `.user.3` 重新导出，再迁移修改。

## 重要约定

- 仓库中的枚举表 `MHST3-in-json/Enums_Internal.json` 与 `natives/` 同级。`convert.bat` 按此结构整理输出。直接运行 `main.py` 或使用网页时，枚举表写入指定的输出目录。
- `-s/--schema-path` 必须传具体的 RE_RSZ 模板 JSON 文件，不能传目录。
- 程序不会自动寻找 `rsz*.json`、`il2cpp_dump.json` 或 `Enums_Internal.json`。
- 默认 magic 为 `USR_MAGIC = 0x00525355`、`RSZ_MAGIC = 0x005A5352`，可通过命令行或类参数覆盖。
- 旧的 `user3_exporter.py` 和 `mhst3_json` 兼容入口已经移除，新代码请统一从 `pyreuser3` 导入。

