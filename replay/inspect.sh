set -eu
sha256sum /inputs/change.crate /tmp/commitkin-crate/src/zio.rs Cargo.lock tests/quine.out tests/message_test.rs
rustc -vV
cargo metadata --frozen --format-version 1 --config /tmp/commitkin-patch.toml --filter-platform "$(rustc -vV | sed -n 's/^host: //p')" | python3 -c '
import json, sys
graph=json.load(sys.stdin)
nodes={n["id"]:n for n in graph["resolve"]["nodes"]}
for name in ["pgp","flate2","zlib-rs"]:
    p,=[p for p in graph["packages"] if p["name"]==name]
    print(name,p["version"],p["manifest_path"],nodes[p["id"]]["features"])
    if name=="flate2":
        assert p["manifest_path"]=="/tmp/commitkin-crate/Cargo.toml" and p["version"]=="1.1.10"
        assert set(nodes[p["id"]]["features"])=={"any_impl","any_zlib","zlib-rs"}
'
