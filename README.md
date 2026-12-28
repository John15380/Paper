# 小组报告 LaTeX 模板

以信息系统设计报告为例，包含四人小组封面、总目录、两张分部页、九个章节和参考文献。
主文件是 `thesis.tex`，版式设置在 `thesis.sty`。可直接编译占位版本。

## 填写封面

复制 `cover.example.tex` 并将副本命名为 `cover.local.tex`。
只在副本中填写课程、报告题名、组号、成员姓名及学号、教师、助教和分部页标题。
Git 默认忽略该副本和生成的 PDF。请保留示例文件中的占位符。
实际编译的 PDF 会在封面、页眉和文档属性中显示填写的信息，公开分享前请先核对。

## 编译

本地验证环境为 macOS、TeX Live 2024、LuaLaTeX、BibTeX、latexmk 和 GNU Make。
建议组员统一 TeX Live 年份。所有命令均在本目录执行。

| 命令 | 文件 | 用途 |
| --- | --- | --- |
| `make example` | `layout-example.pdf` | 单独试排正文、时序图、三线表和用例规约，源文件为 `examples/layout.tex`。 |
| `make portable` | `thesis-portable.pdf` | 组员校对。采用 TeX Live 自带的 FandolSong、FandolHei 常规体和 TeX Gyre Termes。 |
| `make release` | `thesis.pdf` | 交稿。检查正式字体、引用、缺字和内容溢出。检查失败时保留已有 PDF 和本次编译日志。 |
| `make release preview` | 上述正式版和 `thesis-preview.pdf` | 另用 Ghostscript 生成文字转轮廓的兼容预览版。该副本不能直接复制文字。 |
| `make` | `thesis.pdf` | 日常编译，字体不齐会切换到协作配置，请查看输出中的 REPORT-FONTS。 |
| `make clean` | 保留 PDF | 清理编译中间文件，保留字体和缓存。 |

正式版使用 FandolSong 常规体及粗体、华文黑体（STHEITI.ttf）和 Times New Roman。
后两者从本机读取。首次生成正式版需要安装了 fonttools 的 Python 3。
如自动查找失败，用 `make release PYTHON=/path/to/python3` 指定解释器。
构建会从 TeX Live 的 FandolSong 自动生成两份 TrueType 文件，用于改善预览器兼容性。
无需传送本机字体、`.fonts/` 或 `.tex-cache/`。首次编译需要建立字体缓存。

没有系统字体的组员可直接使用 `make portable`。在线编辑时，以 `thesis.tex`
为主文件，选择 LuaLaTeX，不上传隐藏缓存目录，即可使用协作字体。
协作版和正式版可能有不同的换行、页数。合稿后用同一台机器运行
`make release preview`，以正式版校对分页和图表位置。

## 分工和文件位置

| 部分 | 章节文件 | 图片目录 |
| --- | --- | --- |
| 商业计划书 | `01-scenario.tex`、`02-problems.tex`、`03-requirements.tex`、`04-value.tex` | `figures/business/` |
| 系统设计 | `01-scope.tex`、`02-process.tex`、`03-use-cases.tex`、`04-uml.tex`、`05-architecture.tex` | `figures/system/` |

每位组员直接编辑对应的章节。新增章节时，在主文件相应位置增加
`\input{chapters/目录/文件名.tex}`。不要在章节中重复声明文档类或导入宏包。
封面每位组员使用一行 `\addmember{姓名}{学号}`，名单行距由模板控制。

## 写作约定

- 两部分的一级标题分别从“一”开始。目录显示分部、一级和二级标题。三级标题仅在正文显示。
- 标题后的 `\label` 应保持全篇唯一。引用时写 `见\ref{sec:scenario}和\ref{sec:scope}`，
  自动得到“见第一部分第一节和第二部分第一节”。不要再手写“第”“节”。
- 例如 `\ref{sec:actors}` 对应“第二部分第三节（一）”。调整章节顺序时保留标签，重新编译即可。
- 图题放在图下，表题放在表上，标签紧跟 `\caption`。图、表各自在全篇连续编号。
  使用 `图~\ref{fig:use-cases}` 和 `表~\ref{tab:requirements}` 引用。
- 文献在正文写 `\cite{omg-uml}`，使用 GB/T 7714 顺序编码。参考文献页只收录实际引用的条目。
- 交稿检查失败时查看 `.thesis-build/thesis.log` 与 `.thesis-build/thesis.blg`。修正后重新编译。

## 图表间距

正文各级标题的段前和段后间距相等，一级各 11 磅，二级各 8 磅，三级各 5 磅。
正文为 11 磅字、19 磅行距，段间距 2 磅。表格和题注行距为 17 磅。
图题在图下，表题在表上，距图表 6 磅。来源行与上方内容间距为 4 磅。
文中图表与正文的基础间距是 19 磅，页顶或页底是 22 磅，连续浮动体之间是 18 磅。
分页时允许小幅伸缩。建议把图表放在首次引用它的段落之后，避免用空行或
`\vspace` 反复补空白。若图片文件自带宽白边，先裁去白边。

### 外部图片

把图片放在 `figures/system/` 后，按以下格式引用。宽度和来源均可省略。
图中含文字时优先使用裁边后的矢量 PDF。下例图片名需替换为实际文件名。

```tex
\reportfigure[.9\linewidth]{system/use-cases.pdf}
  {系统用例图}{fig:use-cases}[小组根据访谈记录绘制。]
```

### 三线表

`X` 列自动分配剩余宽度并换行。表头由环境单独排版，数据行末尾加换行符。
适合一页内的表。已有的 `threelines` 写法仍可使用。

```tex
\begin{reporttable}{功能需求}{tab:requirements}{lX}
  {编号 & 需求描述}[根据业务流程整理。]
FR-01 & 查询可用时段。\\
FR-02 & 核对提交结果。\\
\end{reporttable}
```

### 用例规约

`usecase` 可以在行间分页，续页重复表题和列名。长流程按步骤拆成多行，
单行不能跨页。完整范例见 `examples/layout.tex`。

```tex
\begin{usecase}{预约讨论室用例规约}{tab:book}
  \casefield{用例编号}{UC-01}
  \casefield{主要参与者}{预约人}
  \casefield{前置条件}{预约人已登录。}
  \casefield{触发事件}{预约人提交申请。}
  \casefield{基本流程 1}{核对预约条件。}
  \casefield{基本流程 2}{保存预约结果。}
  \casefield{备选流程}{时段冲突时推荐其他房间。}
  \casefield{异常流程}{连接中断时查询提交状态。}
  \casefield{后置条件}{成功后可查询到有效的预约编号。}
\end{usecase}
```
