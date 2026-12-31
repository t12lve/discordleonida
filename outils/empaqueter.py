"""Empaquete DiscordLeonida dans dist/ :
  - dist/DiscordLeonida-v<V>-Portable.zip  (pack portable < 1,95 Mo, SANS binaires VISE)
  - dist/DiscordLeonida-Setup-v<V>.exe     (installeur Inno Setup 6 autonome avec deps VISE MIT propres)
  - dist/SHA256SUMS.txt

Usage :
  python outils/empaqueter.py [--version 0.9.2] [--vise-dir <chemin>] [--rebuild] [--dry-run]
"""
import argparse
import hashlib
import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_VERSION = "0.9.2"
DEFAULT_VISE_DIR = Path(os.environ.get("VISE_RUNTIME_DIR", r"D:\Kiffeur\runtime\native"))
ISCC_CANDIDATES = (
    Path(r"C:\Users\t12lve\AppData\Local\Programs\Inno Setup 6\ISCC.exe"),
    Path(r"C:\Program Files (x86)\Inno Setup 6\ISCC.exe"),
    Path(r"C:\Program Files\Inno Setup 6\ISCC.exe"),
)

# Strict MIT-only VISE runtime allowlist (NEVER bundles third-party mods, logs, or game files!)
VISE_ROOT_FILES = (
    "xinput1_4.dll",
    "vise_core.dll",
    "ViceHook.dll",
    "ViceHook.ini",
    "vise-bundle.json",
)
VISE_PLUGINS = (
    "vise-luau.asi",
    "vise-mnk.asi",
    "vise-vfs.asi",
)
VISE_PROFILES = (
    "1.0.2.1.json",
    "natives.1.0.2.1.json",
)
FORBIDDEN_MARKERS = ("kiffeurs", "shuttersix", "nativequit", "forzavice", "phone_discord_data")
PORTABLE_ZIP_LIMIT = 1_950_000


def stage_clean_vise(vise_dir: Path, dst: Path) -> int:
    if not vise_dir.is_dir():
        raise FileNotFoundError(f"VISE runtime directory not found: {vise_dir}")
    if dst.exists():
        shutil.rmtree(dst)
    dst.mkdir(parents=True, exist_ok=True)
    count = 0

    for name in VISE_ROOT_FILES:
        src = vise_dir / name
        if not src.is_file():
            raise FileNotFoundError(f"Missing VISE root file: {src}")
        shutil.copy2(src, dst / name)
        count += 1

    plugins_dst = dst / "plugins"
    plugins_dst.mkdir(parents=True, exist_ok=True)
    for name in VISE_PLUGINS:
        src = vise_dir / "plugins" / name
        if not src.is_file():
            raise FileNotFoundError(f"Missing VISE plugin: {src}")
        shutil.copy2(src, plugins_dst / name)
        count += 1

    profiles_dst = dst / "profiles"
    profiles_dst.mkdir(parents=True, exist_ok=True)
    for name in VISE_PROFILES:
        src = vise_dir / "profiles" / name
        if not src.is_file():
            raise FileNotFoundError(f"Missing VISE profile: {src}")
        shutil.copy2(src, profiles_dst / name)
        count += 1

    lib_src = vise_dir / "scripts" / "lib"
    lib_dst = dst / "scripts" / "lib"
    lib_dst.mkdir(parents=True, exist_ok=True)
    if lib_src.is_dir():
        for f in sorted(lib_src.iterdir()):
            if not f.is_file() or f.suffix.lower() not in (".luau", ".png"):
                continue
            low = f.name.lower()
            if any(m in low for m in FORBIDDEN_MARKERS):
                raise RuntimeError(f"Forbidden file in VISE scripts/lib: {f.name}")
            shutil.copy2(f, lib_dst / f.name)
            count += 1

    for f in dst.rglob("*"):
        if f.is_file() and any(m in str(f.relative_to(dst)).lower() for m in FORBIDDEN_MARKERS):
            raise RuntimeError(f"Forbidden third-party file staged: {f}")

    return count


def make_zip(src_dir: Path, zip_path: Path, root_name: str) -> int:
    if zip_path.exists():
        zip_path.unlink()
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for f in sorted(src_dir.rglob("*")):
            if f.is_file():
                zf.write(f, (Path(root_name) / f.relative_to(src_dir)).as_posix())
    return zip_path.stat().st_size


def sha256_file(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def find_iscc() -> Path:
    found = shutil.which("ISCC")
    if found:
        return Path(found)
    for c in ISCC_CANDIDATES:
        if c.is_file():
            return c
    raise FileNotFoundError("ISCC.exe (Inno Setup 6) not found")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--version", default=DEFAULT_VERSION)
    ap.add_argument("--vise-dir", type=Path, default=DEFAULT_VISE_DIR)
    ap.add_argument("--rebuild", action="store_true", help="Recompile plugin/phone_discord.asi before packaging")
    ap.add_argument("--dry-run", action="store_true", help="Stage deps & images without compiling Inno Setup")
    args = ap.parse_args()

    asi_path = ROOT / "plugin" / "phone_discord.asi"
    if args.rebuild or not asi_path.is_file():
        print("[1/5] Building plugin/phone_discord.asi...")
        subprocess.run(["cmd", "/c", str(ROOT / "plugin" / "build.cmd")], check=True)
    if not asi_path.is_file():
        raise FileNotFoundError(f"Missing compiled plugin: {asi_path}")

    print("[2/5] Generating installer wizard artwork...")
    subprocess.run([sys.executable, str(ROOT / "outils" / "images_installeur.py")], check=True)

    print("[3/5] Staging clean MIT VISE dependencies...")
    deps_dir = ROOT / "installeur" / "_deps_vise"
    n_deps = stage_clean_vise(args.vise_dir, deps_dir)
    deps_mb = sum(f.stat().st_size for f in deps_dir.rglob("*") if f.is_file()) / (1024 * 1024)
    print(f"      Staged {n_deps} VISE files ({deps_mb:.2f} MB) from {args.vise_dir}")

    print("[4/5] Building portable ZIP...")
    dist_root = ROOT / "dist"
    stage_dir = dist_root / "DiscordLeonida-Portable"
    if stage_dir.exists():
        shutil.rmtree(stage_dir)
    shutil.copytree(ROOT / "paquet", stage_dir)
    (stage_dir / "plugins").mkdir(parents=True, exist_ok=True)
    (stage_dir / "scripts").mkdir(parents=True, exist_ok=True)
    shutil.copy2(asi_path, stage_dir / "plugins" / "phone_discord.asi")
    shutil.copy2(ROOT / "scripts" / "phone_discord.luau", stage_dir / "scripts" / "phone_discord.luau")
    shutil.copytree(
        ROOT / "scripts" / "phone_discord",
        stage_dir / "scripts" / "phone_discord",
        ignore=shutil.ignore_patterns("frame_*", "bar_*", "kb_*"),
    )
    shutil.copy2(ROOT / "NOTICE.md", stage_dir / "NOTICE.txt")
    shutil.copy2(ROOT / "plugin" / "WebView2-LICENSE.txt", stage_dir / "WebView2-LICENSE.txt")

    portable_name = f"DiscordLeonida-v{args.version}-Portable.zip"
    portable_zip = dist_root / portable_name
    pz_size = make_zip(stage_dir, portable_zip, "DiscordLeonida")
    print(f"      {portable_zip} ({pz_size:,} B / ceiling {PORTABLE_ZIP_LIMIT:,} B)")
    if pz_size > PORTABLE_ZIP_LIMIT:
        raise RuntimeError(f"Portable ZIP exceeds safety ceiling: {pz_size:,} B")

    if args.dry_run:
        print("[dry-run] Skipping Inno Setup compilation.")
        return

    print("[5/5] Compiling Inno Setup 6 standalone installer...")
    iscc = find_iscc()
    iss = ROOT / "installeur" / "DiscordLeonida.iss"
    subprocess.run([str(iscc), "/Qp", f"/DVersion={args.version}", str(iss)], check=True)

    setup_name = f"DiscordLeonida-Setup-v{args.version}.exe"
    setup_path = dist_root / setup_name
    if not setup_path.is_file():
        raise FileNotFoundError(f"Expected setup executable not produced: {setup_path}")

    lines = []
    for name in (setup_name, portable_name):
        p = dist_root / name
        digest = sha256_file(p)
        lines.append(f"{digest}  {name}")
        print(f"      {name}: {p.stat().st_size:,} B  sha256={digest}")
    sums = dist_root / "SHA256SUMS.txt"
    sums.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    print(f"Done -> {dist_root}")


if __name__ == "__main__":
    main()
