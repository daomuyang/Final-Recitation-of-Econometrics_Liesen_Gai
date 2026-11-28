# 计量经济学期末论文复现

## 复现论文

衣长军, 赵晓阳. 数字化转型能否提升中国跨国企业海外投资效率[J].
《中国工业经济》, 2024(1): 150-169.

## 目录

- `原文与数据包/`：期刊原文、官方 ZIP、作者原始程序和已提取数据。
- `复现代码/`：可执行的 Stata 复现程序、绘图脚本和依赖说明。
- `复现结果/`：回归日志、完整的系数/标准误/显著性结果 CSV。
- `图表/`：报告使用的三张图。
- `报告/`：LaTeX 源文件和编译后的 PDF。

## 复现范围

- 完整复现原文表2描述性统计。
- 完整复现正文表3、4、5、7、8、9、10。
- 复现附录中的替换变量、样本期间调整和剔除美国样本稳健性检验。
- 表6的Heckman两阶段模型因方法超出课程主线并涉及200余万条观测而跳过，报告中已说明。
- 正文8个核心回归表完成7个，完成率87.5%。
- `main_replication.do` 默认不运行Heckman；将其中的 `global run_heckman` 改为1可选择性运行。

## 运行

需要 Stata/MP 18。首次运行时安装依赖：

```stata
do setup_stata_packages.do
```

然后在 `复现代码/` 目录执行：

```bash
stata-mp -b do main_replication.do
python3 make_figures.py
python3 verify_results.py
```

表9的组间差异检验单独保存为 `table9_group_difference.do`。该检验不在作者公开原程序中，
本文使用国家层面聚类的固定效应分组模型和1,000次置换检验补充核验：

```bash
stata-mp -b do table9_group_difference.do
```

也可使用：

```bash
chmod +x run_all.sh
./run_all.sh
```

## 数据下载

- 文章页：<https://ciejournal.ajcass.com/Magazine/Show?id=89908>
- 原文PDF：<https://ciejournal.ajcass.com/UploadFile/Issue/201606280001/2024/2//20240205104041WU_FILE_0.pdf>
- 数据与代码ZIP：<https://ciejournal.ajcass.com/UploadFile/Issue/201606280001/2024/2//20240205104206WU_FILE_1.zip>

官方压缩包已通过 `unzip -t` 完整性测试，共13个条目，字节数为
197,495,783；SHA-256为
`1bfa307feb2f3d5338bac89fe77745188787e50740be1c8694a9cfca9d9a41d7`。
校验值及文件清单见 `原文与数据包/SHA256SUMS.txt` 与
`原文与数据包/数据包清单.txt`。

原始数据与代码版权归原作者及《中国工业经济》所有，仅用于课程复现。
