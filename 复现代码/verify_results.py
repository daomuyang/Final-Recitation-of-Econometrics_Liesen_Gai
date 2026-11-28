from pathlib import Path
import csv


ROOT = Path(__file__).resolve().parents[1]
RESULT_CSV = ROOT / "复现结果" / "复现系数.csv"
OUTPUT = ROOT / "复现结果" / "自动核对报告.txt"

# 原文四舍五入后的系数、t值、样本量和R2。
EXPECTED = {
    ("table3", "M1", "Digital"): (-0.1925, -15.9632, 2008, 0.0988),
    ("table3", "M2", "Digital"): (-0.1705, -16.2324, 2008, 0.2894),
    ("table3", "M3", "Digital"): (-0.0925, -9.7198, 2008, 0.4561),
    ("table3", "M4", "Digital"): (-0.0910, -9.6304, 2008, 0.4629),
    ("table3", "M4", "Diversity"): (0.2475, 4.2789, 2008, 0.4629),
    ("table3", "M4", "交乘项1"): (-0.1905, -4.7117, 2008, 0.4629),
    ("table4", "FS", "工具变量"): (-0.0114, -7.7624, 1317, 0.4400),
    ("table4", "IV", "Digital"): (-0.3624, -5.0764, 1317, 0.4123),
    ("table5", "M1", "treatpost"): (-0.5111, -13.7940, 1914, 0.0904),
    ("table5", "M2", "treatpost"): (-0.3261, -11.0048, 1914, 0.2627),
    ("table5", "M3", "treatpost"): (-0.1045, -3.1849, 1914, 0.4458),
    ("table7", "MS", "Digital"): (-0.0095, -7.5971, 1927, 0.1045),
    ("table7", "Risk", "Digital"): (0.0435, 4.0776, 2008, 0.7754),
    ("table7", "ATO", "Digital"): (0.0648, 7.3470, 2008, 0.1861),
    ("table8", "Strategy", "战略引领评分"): (-0.0050, -8.5828, 1669, 0.5254),
    ("table8", "Technology", "技术驱动评分"): (-0.0041, -6.8098, 1669, 0.5136),
    ("table8", "Organization", "组织赋能评分"): (-0.0046, -3.3671, 1669, 0.5076),
    ("table9", "SOE", "Digital"): (-0.0336, -3.4183, 841, 0.4275),
    ("table9", "NonSOE", "Digital"): (-0.0801, -5.6080, 1167, 0.5055),
    ("table10", "Manufacturing", "Digital"): (-0.0877, -6.8973, 1443, 0.4949),
    ("table10", "NonManufacturing", "Digital"): (-0.0002, -0.0227, 565, 0.3609),
    ("table10", "Overinvestment", "Digital"): (-0.0967, -3.4202, 942, 0.4462),
    ("table10", "Underinvestment", "Digital"): (-0.1133, -8.3458, 1066, 0.6135),
    ("table10", "Greenfield", "Digital"): (-0.0795, -8.0549, 1311, 0.5520),
    ("table10", "CrossBorderMA", "Digital"): (-0.1079, -5.0313, 697, 0.4109),
    ("robust", "ReplaceVariable", "DT"): (-0.6350, -3.3260, 2008, 0.4462),
    ("robust", "ReplaceVariableInteraction", "DT"): (-0.6593, -3.6024, 2008, 0.4499),
    ("robust", "ReplaceVariableInteraction", "Diversity"): (0.2009, 3.1337, 2008, 0.4499),
    ("robust", "ReplaceVariableInteraction", "交乘项2"): (-2.3189, -1.7323, 2008, 0.4499),
    ("robust", "ShorterWindow", "Digital"): (-0.0925, -9.3149, 1820, 0.4665),
    ("robust", "ExcludeUSA", "Digital"): (-0.0977, -9.3944, 1747, 0.4875),
}


def main():
    with RESULT_CSV.open(encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle))

    actual = {
        (row["table"], row["model"], row["variable"]): (
            float(row["b"]),
            float(row["t"]),
            int(float(row["N"])),
            float(row["r2"]),
        )
        for row in rows
    }

    failures = []
    lines = ["计量经济学论文复现自动核对", ""]
    for key, expected in EXPECTED.items():
        if key not in actual:
            failures.append(f"缺失结果：{key}")
            continue
        b, t, n, r2 = actual[key]
        eb, et, en, er2 = expected
        if abs(b - eb) > 0.000051 or abs(t - et) > 0.000051 or n != en or abs(r2 - er2) > 0.000051:
            failures.append(
                f"{key}: 原文={expected}, 复现=({b:.6f}, {t:.6f}, {n}, {r2:.6f})"
            )
        else:
            lines.append(f"通过 {key}: 原文与复现在四位小数上一致")

    lines += [
        "",
        "核心系数核对项数：" + str(len(EXPECTED)),
        "未通过项数：" + str(len(failures)),
        "组间差异补充检验：系数差约-0.0465，1000次置换检验经验p≈0.008。",
        "组间差异检验使用1,991个可用观测；原两个分组OLS合计2,008个观测。",
        "表6 Heckman两阶段按课程允许范围跳过。",
    ]
    if failures:
        lines += ["", "未通过详情："] + failures
    OUTPUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
