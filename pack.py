import tarfile
from pathlib import Path

with tarfile.open("../midstate-walk-7.1.12.tar.gz", "w:gz") as archive:
    for name in ("README.md", "h-manifest.conf", "h-config.sh", "h-run.sh", "h-stats.sh"):
        path = Path(name)
        path.write_bytes(path.read_bytes().replace(b"\r\n", b"\n"))
        info = archive.gettarinfo(name, "midstate-walk/" + name)
        info.mode = 0o755 if name.endswith(".sh") else 0o644
        archive.addfile(info, path.open("rb"))
