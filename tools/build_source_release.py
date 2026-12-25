"""Produce an offline, deterministic source ZIP, excluding the Godot engine."""
from pathlib import Path
from argparse import ArgumentParser
from io import BytesIO
import zipfile

ROOT = Path(__file__).resolve().parents[1]
FILES = (
    ".github/workflows/ci.yml", ".github/workflows/godot-exploration.yml",
    ".gitignore", "LICENSE", "README.md", "CHANGELOG.md", "core.py",
    "docs/ENGENHARIA_REVERSA.md", "project.godot", "scenes/main.tscn",
    "scripts/ocean.gd", "scripts/oxygen_rules.gd", "scripts/submarine.gd",
    "tests/test_core.py", "tests/test_oxygen.gd", "tests/test_scene_outcome.gd",
    "tests/test_scene_start.gd", "tests/test_scene_restart.gd", "tests/test_package.py",
    "tools/build_source_release.py",
)


def build(destination: Path):
    buffer = BytesIO()
    with zipfile.ZipFile(buffer, "w", compression=zipfile.ZIP_STORED) as archive:
        for name in sorted(FILES):
            source = ROOT / name
            if source.is_symlink() or not source.is_file():
                raise ValueError(f"Missing or linked source: {name}")
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            archive.writestr(info, source.read_bytes())
    with destination.open("xb") as output:
        output.write(buffer.getbuffer())


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="new ZIP path")
    args = parser.parse_args()
    try:
        build(args.output)
    except (OSError, ValueError) as error:
        parser.exit(2, f"Cannot create source ZIP: {error}\n")
