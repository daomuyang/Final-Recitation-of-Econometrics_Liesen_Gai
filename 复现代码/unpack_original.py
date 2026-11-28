from pathlib import Path
from zipfile import ZipFile


ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / "原文与数据包" / "数据与代码_原始包.zip"
OUTPUT = ROOT / "原文与数据包" / "原始数据与代码"


def decoded_name(info):
    try:
        return info.filename.encode("cp437").decode("gbk")
    except (UnicodeEncodeError, UnicodeDecodeError):
        return info.filename


def main():
    if not ARCHIVE.exists():
        raise FileNotFoundError(ARCHIVE)

    OUTPUT.mkdir(parents=True, exist_ok=True)
    with ZipFile(ARCHIVE) as archive:
        for info in archive.infolist():
            name = decoded_name(info)
            target = OUTPUT / name
            if info.is_dir():
                target.mkdir(parents=True, exist_ok=True)
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            with archive.open(info) as src, target.open("wb") as dst:
                while chunk := src.read(4 * 1024 * 1024):
                    dst.write(chunk)
            print(name)


if __name__ == "__main__":
    main()
