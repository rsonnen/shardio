"""Round-trip blobs through an installed shardio, to check a built distribution works."""

import tempfile
from pathlib import Path

from shardio import ShardReader, ShardWriter, reindex


def main() -> None:
    entries = {f"entry-{i:03d}": bytes([i]) * (i + 1) for i in range(25)}
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp) / "set"
        with ShardWriter(root, entries_per_shard=10) as w:
            for name, data in entries.items():
                w.add(name, data, metadata={"size": len(data)})

        (root / "index.parquet").unlink()
        reindex(root)

        with ShardReader(root) as r:
            assert dict(r.iter()) == entries
            assert r.read("entry-007") == entries["entry-007"]
            assert r.metadata.num_rows == len(entries)
    print("smoke test passed")


if __name__ == "__main__":
    main()
