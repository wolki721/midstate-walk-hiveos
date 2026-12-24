# Midstate Walk for HiveOS

Unofficial NVIDIA wrapper. Downloads the official Linux amd64 v7.1.12 release on first start and checks its SHA-256 before extraction. Upstream source and license at https://github.com/ciphernom/midstate/tree/v7.1.12

- Custom miner name midstate-walk
- Installation URL https://github.com/wolki721/midstate-walk-hiveos/releases/download/v7.1.12/midstate-walk-7.1.12.tar.gz
- Template %WAL%.%WORKER_NAME% with a reusable 72-hex Midstate MSS address
- Pool host:port or stratum+tcp://host:port
- Pass for Midwimble public address (mw1 or mwpq1). No private keys.
- Extra config optional CUDA indexes such as 0,1,2. Empty selects all.
- GPU backend may fall back to CPU if no CUDA devices pass. Only CUDA rates are reported. Per-card speed is the session average. Dashboard bound to localhost:8546.
- Requires curl, jq, nvidia-smi, Bash and available port 8546. Use one instance.
- Build from this directory with python pack.py
