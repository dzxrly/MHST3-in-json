# 从0开始的JSON大包导出教程

阅读前应该了解的事项和工具准备：

- 仅支持Windows运行环境，其他系统自己想办法调整操作；
- 游戏本身需要是卡婊的RE引擎，并且了解这个项目目前只将已解包的`.user.3`和`.msg.23`原件导出为JSON（不负责从包体解包再转换）；
- 需要有其他大佬为游戏生成了`.list`文件，例如[这个项目](https://github.com/Ekey/REE.PAK.Tool/tree/main/Projects)
  ，或使用[ree-path-searcher](https://github.com/eigeen/ree-path-searcher)软件自行构建；
- 需要[REFramework](https://github.com/praydog/REFramework)更新了对游戏的支持，能导出`il2cpp_dump.json`文件；
- 准备工具：
    - [x64dbg](https://x64dbg.com/)（64位版本）
    - [ScyllaHide](https://github.com/x64dbg/scyllahide)
    - [REFramework/reversing/rsz](https://github.com/praydog/REFramework/tree/master/reversing/rsz)（读一下对应的说明会更方便理解）
    - [ree-pak-rs](https://github.com/eigeen/ree-pak-rs)
    - Python 3.14 运行环境（整仓库使用[requirements.txt](../requirements.txt)，`REMSG_Converter` 2.0.1 声明 Python `>=3.14`；仅在外部项目独立导入 `pyreuser3` 库时单独安装 `"pyreuser3==0.10.3"`）

## 0 RE_RSZ模板生成

RE_RSZ模板文件即仓库中的[rszmhst3.json](../rszmhst3.json)，记录了各种数据的地址信息，是整个仓库用于导出`.user.3`数据包的基础。

### 0.1 游戏EXE的Dump

ScyllaHide本质上就是一个x64dbg的插件，用于进行部分伪装。假设已经完成了x64dbg的安装，并且下载好了ScyllaHide，那么可以在
`ScyllaHide/x64dbg/x64/plugins`中找到如图所示的插件文件。

![ScyllaHide/x64dbg/x64/plugins`下的插件文件](../img/1.png)

将这些文件全部复制到`x64dbg/release/x64/plugins`目录下即完成了ScyllaHide插件的安装。

随后，启动x64dbg（即`x64dbg/release/x64/x64dbg.exe`
），以及游戏本身，进一步操作前请确保游戏已经进入了标题页面。在x64dbg的左上角菜单栏点击“文件”，在展开菜单中点击“附加”，在弹出的附件窗口中找到对应的游戏进程，比如物语3的
`MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION.exe`。随后，会显示一个这样的页面，重点关注左下角最底下的状态信息。

![x64dbg运行时页面](../img/2.png)

可以看到下方显示：已暂停 INT3 断点
xxxxxx，而不是Successful，说明需要ScyllaHide出马。此时，在x64dbg的上方菜单栏点击“插件”，选择“ScyllaHide”，再选择“Options”，会看下图的弹窗。

![ScyllaHide弹窗](../img/3.png)

对于物语3只需要维持默认即可（其他游戏我建议你直接问Ai这些选项都是干啥的，因为我也不知道），随后点击“OK”按钮。正常情况下，可能会弹出一个无关紧要的窗口，让你再点一个新的“OK”，点就完事了，随后x64dbg的左下角信息会发生变化。

![附加成功的提示](../img/4.png)

看到Successful就说明附加成功了，此时在x64dbg上方的菜单栏里找到红框圈出来的按钮：

![Dump按钮](../img/5.png)

会看到一个弹窗，在上方的下拉菜单里找到你需要的游戏，比如我这里的`MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION.exe`。

![Dump弹窗的下拉框](../img/7.png)

选好后，点击下图中红圈圈出来的“Dump”按钮：

![Dump弹窗](../img/6.png)

会出现一个文件对话框，正常来说，应该显示你的游戏的exe+dump标识，比如图中的
`MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION_dump.exe`，如果不是则说明你在上一步骤中的下拉框选错了。

![Dump文件保存对话框](../img/8.png)

点击“保存”后，回到原本的弹窗中，能看到Dump success字样，说明dump成功了。

![Dump成功](../img/9.png)

此时，你就完成了游戏exe的Dump，可以进行随后的步骤了。

### 0.2 `il2cpp_dump.json`的生成

为对应的游戏安装`REFramework`随后进入到游戏的标题页面，在REF的菜单中点击“DeveloperTools”，然后再点击“ObjectExplorer”，随后，点击”Dump
il2cpp json Only“。

![REF操作](../img/10.png)

等待读条完成即可。

### 0.3 获取RE_RSZ模板

经过上述步骤：0.1和0.2，你的游戏根目录下应该存在两个文件，一个是`xxx_dump.exe`，一个是`il2cpp_dump.json`，对于我这里的物语3，则有：

1. MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION_dump.exe
2. il2cpp_dump.json

确保你已经下载了[https://github.com/praydog/REFramework/tree/master/reversing/rsz](https://github.com/praydog/REFramework/tree/master/reversing/rsz)
目录下的四个文件，特别是两个`.py`文件和对应的PyPi包依赖文件`requirements.txt`，并且安装了依赖的PyPi包。

按照[说明](https://github.com/praydog/REFramework/blob/master/reversing/rsz/readme.md)
里写的直接在命令行里执行对应的命令即可，例如我这里要导出物语3的RE_RSZ模板，因此执行如下命令：

```bash
python .\emulation-dumper.py --p="游戏根目录/MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION_dump.exe" --il2cpp_path="游戏根目录/il2cpp_dump.json" --test_mode=False
```

执行该命令，等待运行完成，会显示`100.000000%Finished. Dumping to native_layouts.json`，并且生成两个新的文件：

1. dump_ MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION_dump.exe.txt
2. native_layouts_MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION_dump.exe.json

完成上述步骤后，再执行（内容记得根据上面生成的内容修改）：

```bash
python .\non-native-dumper.py --out_postfix="mhst3" --natives_path=".\native_layouts_MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION_dump.exe.json" --il2cpp_path="游戏根目录/il2cpp_dump.json" --use_typedefs=False --use_hashkeys=True
```

运行完成后，就能看到最终生成的RE_RSZ模板文件：`rszmhst3.json`。

> 上述通用流程产出的模板需要与本仓库当前已修正的版本区分。复现当前 MHST3 数据包时，请优先使用仓库随附的 [rszmhst3.json](../rszmhst3.json) 与同版 `il2cpp_dump.json`，不要用通用流程重新生成的文件自动覆盖它。

## 1 `.user.3`和`.msg.23`数据包导出

- `.user.3`：使用上面提到的[ree-pak-rs](https://github.com/eigeen/ree-pak-rs)工具解包导出所有`.user.3`文件，推荐在软件左下角的过滤器里输入
  `.user.3`并点击”应用过滤器“。此时加载文件树就只剩下正确的文件了，找的目录提取保存即可。

![`.user.3`数据包导出](../img/11.png)

- `.msg.23`：同理，使用上面提到的[ree-pak-rs](https://github.com/eigeen/ree-pak-rs)工具解包导出所有`.msg.23`
  文件，推荐在软件左下角的过滤器里输入`.msg.23`并点击”应用过滤器“。此时加载文件树就只剩下正确的文件了，找的目录提取保存即可。

## 2 执行本仓库代码

仓库的命令行入口是 [main.py](../main.py)，它调用 PyREUser3 0.10.3 解析 `.user.3`，并通过 `REMSG_Converter` 2.0.1（提交 `4289554`）转换 `.msg.23`。

> - `readable`：默认导出的只读 JSON 格式（后缀 `.user.3.json`），用于查阅，不可封包。
> - `repack`：可封包的完整实例表 JSON 格式（后缀 `.user.3.pack.json`），顶层声明 `_format: "re_user3_pack_v5"` 与整数 `_version: 5`。
> - `RSZ`：`.user.3` 内嵌的序列化数据块；`_version` 是 `repack` JSON 格式版本，`_layout.rsz_version` 才是原文件 `RSZ` 二进制头的实际版本号。
> - `_layout` / `_usr` / `_rsz`：`repack` 文档中记录原始 `.user.3` 物理容器布局与依赖表的元数据字段。修改时须保留 `_layout`、`_usr.header_padding_hex`、`_usr.userdata`、`_usr.info` 和 `_rsz.userdata` 不变；新增或修改非空 `Resource` 路径时，须在 `_usr.resources` 中登记。
> - `_roots` / `_instances`：`repack` 文档中的根实例编号数组与稠密实例表（回调和读取根对象字段时使用）。
> - `raw` 字段用十六进制字符串保存原始字节。
> - `NaN`：表示非数值；`Infinity` 和 `-Infinity` 分别表示正无穷和负无穷。
> - `crc?` / `soundId`：`.msg.23.json` 条目中同一数值字段在旧版与 REMSG_Converter 2.0.1 新版导出中的键名。

新的执行逻辑有四个重点：

1. 所有依赖文件都必须显式传入，不会自动寻找`rsz*.json`、`il2cpp_dump.json`或`Enums_Internal.json`；
2. `.user.3` 默认导出为只读 `readable` JSON（`.user.3.json`），不能直接封回；需要封包时，须从原始 `.user.3` 使用 `python -m pyreuser3 export --json-format repack` 专门导出 `.user.3.pack.json`，再执行 `python -m pyreuser3 pack`；
3. 文件magic不再写死，可以通过命令行参数或类参数覆盖，默认值仍是当前项目使用的`0x00525355`和`0x005A5352`；
4. 批处理输出使用Rich，底部固定显示进度条，上方滚动输出当前文件、成功和失败日志。

更完整的CLI、库调用、callback修改和JSON格式说明见[使用手册](./usage.md)。

### 2.1 拉取仓库与子模块

如果你是首次克隆，推荐直接带子模块：

```bash
git clone --recurse-submodules <本仓库地址>
```

如果克隆时没有初始化子模块，请在仓库根目录执行以下命令。

```bash
git submodule update --init --recursive
```

确认目录中存在：

1. [main.py](../main.py)
2. [msg_converter.py](../msg_converter.py)
3. [requirements.txt](../requirements.txt)
4. [REMSG_Converter](../REMSG_Converter)

核心 `.user.3` 转换功能来自已安装的 PyREUser3 软件包，不再以内置源码目录形式保存在本仓库中。

### 2.2 安装依赖

按 2.1 初始化子模块后，激活 Python 3.14 或更高版本的环境并安装依赖。

```bash
python -m pip install -r requirements.txt
```

主 `requirements.txt` 已固定 `pyreuser3==0.10.3`、`chardet==7.8.0`、`mmh3==5.3.2`。不需要再执行 `pip install -r REMSG_Converter/requirements.txt`，也不需要安装子模块的构建依赖（如 `pyinstaller`）。

如果你只想在自己的脚本里独立导入 `pyreuser3`，不需要初始化子模块或安装整仓库依赖，可以直接安装 PyREUser3：

```bash
python -m pip install "pyreuser3==0.10.3"
```

### 2.3 导出`.user.3`和`.msg.23`为JSON

`main.py` 仅提供 `export`（可省略子命令）。请选择上一步解包得到的原件目录或单个 `.user.3`（含 `.user.3.*`）文件。仓库的 `MHST3-in-json/natives/` 目录存放的是导出结果。

- `.user.3` 由 `main.py` 直接调用已安装的 `pyreuser3`（`User3Exporter`）解析，输出同名的 `.user.3.json` 文件，供阅读和分析；非有限浮点数（`NaN`、`Infinity`、`-Infinity`）保留为 `raw` 十六进制字节对象，不再写成 `"NaN"` 字符串。使用仓库 [rszmhst3.json](../rszmhst3.json) 与同版 `il2cpp_dump.json` 时，9 份导航文件在 `via.navigation.MapAttributeHandle` 下的关键资源字段名由 `v0` 更新为 `MapAttributeResourceHandle`。
- 在 [WindManagerSetting.user.3.json](../MHST3-in-json/natives/STM/System/SystemSetting/WindManagerSetting.user.3.json) 中，可以通过 `via.AnimationCurve3D` 的 `XKeys`、`YKeys`、`ZKeys` 读取三轴关键帧。
- `.msg.23` 由 `msg_converter.py` 调用 `REMSG_Converter`（2.0.1）转换为同名 `.msg.23.json`。若输入目录只有消息文件，请使用 `web.py` 的 `/msg` 页面。
- 输出目录会按输入目录的相对路径还原结构。
- [convert.bat](../convert.bat) 依次接受输入目录、dump 文件和包输出根目录，默认使用仓库模板，跳过 `Voxel`，并在成功后将 `Enums_Internal.json` 移到与 `natives/` 同级。要包含 `Voxel`，请直接运行下面的命令。

```bash
python main.py export ^
  -i <解包后的数据根目录> ^
  -s <RE_RSZ模板.json> ^
  -o <JSON输出目录> ^
  -p <il2cpp_dump.json>
```

旧写法仍然可用，不写`export`子命令时默认执行导出：

```bash
python main.py -i <解包后的数据根目录> -s <RE_RSZ模板.json> -o <JSON输出目录> -p <il2cpp_dump.json>
```

常用参数：

- `-i`/`--input-dir`：解包后的数据根目录或单个 `.user.3`（含 `.user.3.*`）原件。
- `-s`/`--schema-path`：RE_RSZ模板JSON文件路径，必须是具体文件，不能传目录（`--schema-dir`已移除）；
- `-o`/`--output-dir`：JSON输出目录；
- `-p`/`--il2cpp-dump-path`：`il2cpp_dump.json`路径，导出时必填；
- `-d`/`--tree-depth`：对象树展开深度，默认`auto`；
- `-x`/`--exclude-regex`：排除相对路径的正则，可重复传多次；
- `--user-magic`：USR文件magic，默认`0x00525355`；
- `--rsz-magic`：RSZ块magic，默认`0x005A5352`。

### 2.4 将JSON封回`.user.3`

`main.py export` 生成的 `.user.3.json` 是只读 `readable` 格式，不能直接封回。修改并封包须从原始 `.user.3` 执行两步流程（使用相同 RE_RSZ 模板和独立输出目录）：

1. 从原始 `.user.3` 专门导出 `repack` 格式（生成 `.user.3.pack.json`）：

```bash
python -m pyreuser3 export --json-format repack ^
  -i <原始.user.3文件或目录> ^
  -s <RE_RSZ模板.json> ^
  -p <il2cpp_dump.json> ^
  -o <repack输出目录>
```

2. 在新导出的 `.user.3.pack.json` 中修改 `_instances` 下的字段值（`v5` 字段键依据当前使用的模板决定，可能含完整嵌套前缀或重名 `#1`、`#2` 编号，以实际导出为准），保留原有版本和布局信息。如果引入新的非空资源路径，请同时在 `_usr.resources` 中登记。本仓库只支持新版，已有旧版修改时，也应将修改应用到这份新文档。然后执行封包命令。

```bash
python -m pyreuser3 pack ^
  -j <repack输出目录或.user.3.pack.json> ^
  -s <RE_RSZ模板.json> ^
  -o <user3输出目录> ^
  -p <il2cpp_dump.json>
```

其中`-p`在封包时是可选的，但如果JSON中使用了枚举成员名或需要经校验的原生结构编码，建议传入`il2cpp_dump.json`。

输出命名规则：

- `xxx.user.3.pack.json -> xxx.user.3`
- `xxx.user.3.*.pack.json -> xxx.user.3.*`
- 批量封包保留相对目录结构，跳过只读 JSON。封包器会逐个校验候选文件是否符合第 5 版格式，详见[使用手册](./usage.md#批量封包目录会扫描哪些-json-文件)。

### 2.5 在其他项目中快速调用

```python
from pyreuser3 import REUser3Converter

converter = REUser3Converter(
    schema_path="D:/schema/rsz_example.json",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
)

# 只读导出（默认 readable，不可封包）
converter.export_file(
    user3_path="D:/game_dump/OtomonData.user.3",
    json_path="D:/json_out/OtomonData.user.3.json",
)

# 可封包导出（repack 格式，生成 .user.3.pack.json）
converter.export_file(
    user3_path="D:/game_dump/OtomonData.user.3",
    json_path="D:/repack_out/OtomonData.user.3.pack.json",
    json_format="repack",
)

converter.pack_file(
    json_path="D:/repack_out/OtomonData.user.3.pack.json",
    user3_path="D:/mod_natives/OtomonData.user.3",
)
```

`REUser3Converter` 与底层类 `User3Exporter`、`User3Packer` 均使用 `schema_path`（`schema_dir` 已移除）；`REUser3Converter` 的 `user_magic` 和 `rsz_magic` 为仅限关键字参数。

如果想在找到指定`.user.3`后直接修改JSON并自动封回，可以使用callback工作流（传入的 `data` 为 `repack` 完整实例表）：

```python
from pathlib import Path
from pyreuser3 import REUser3Converter

converter = REUser3Converter(
    schema_path="D:/schema/rsz_example.json",
    il2cpp_dump_path="D:/game/il2cpp_dump.json",
)

def edit_data(data, source_path: Path):
    root = data["_instances"][str(data["_roots"][0])]["fields"]
    root["_BodyScale"] = 1.0
    return data

converter.patch_directory(
    user3_root="D:/game_dump/natives",
    output_root="D:/mod_natives",
    include_regexes=[r"(^|/)Ot0160_BasicParam\.user\.3$"],
    callback=edit_data,
)
```

callback可以返回新的JSON对象，也可以原地修改`data`后返回`None`。程序会自动把结果封成`.user.3`并写入输出目录。

### 2.6 `.msg.23`转换补充说明

`pyreuser3` 软件包只处理`.user.3`。`.msg.23`转换由根目录的[msg_converter.py](../msg_converter.py)
调用[REMSG_Converter](../REMSG_Converter)子模块（上游 `2.0.1` 标签，提交 `4289554`）完成。只有使用`main.py export`或根目录 `web.py` 的 `/msg` 页面时，程序才会扫描并转换`.msg.23`；`web.py` 根路径 `/` 和 `pyreuser3.web` 仅处理 `.user.3`。如果你只在其他项目中导入`pyreuser3`，不需要依赖`REMSG_Converter`。

仓库现有 `.msg.23.json` 样本仍使用 `crc?` 字段键（尚未用新版重新导出迁移）；后续用 REMSG_Converter 2.0.1 导出时，同一字段值会写入为 `soundId`。

