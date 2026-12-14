#!/bin/bash
set -euo pipefail
# Run in a disposable checkout using rust:1.100.1-bookworm.
candidate=ba2340e2ecf62f23a3b0b532fa612453d210065f
echo "flate2 demo head $candidate"
sha256sum Cargo.toml Cargo.lock tests/message_test.rs tests/quine.out
cargo fetch --locked --quiet
mkdir /inputs /tmp/commitkin-crate /tmp/producer
curl -fsSL "https://codeload.github.com/commitkin/demo-flate2/tar.gz/$candidate" | tar xz --strip-components=1 -C /tmp/producer
export CARGO_NET_OFFLINE=true
(cd /tmp/producer; cargo package --offline --no-verify --allow-dirty --exclude-lockfile)
cp /tmp/producer/target/package/flate2-1.1.10.crate /inputs/change.crate
echo "7ad9711caa6c237e87cbf2a51abbc89eefae5e88f054c637b804b7866286af7a  /inputs/change.crate" | sha256sum -c
tar xzf /inputs/change.crate --strip-components=1 -C /tmp/commitkin-crate
printf '[patch.crates-io]\nflate2 = { path = "/tmp/commitkin-crate" }\n' >/tmp/commitkin-patch.toml
cargo metadata --offline --config /tmp/commitkin-patch.toml --format-version 1 >/dev/null
patch -p1 < replay/fix.patch
echo "0a86292593ab945a0b3401b0784155862ea9c990f1afa00e9bb998ae4ddb1e24  tests/message_test.rs" | sha256sum -c
sh replay/inspect.sh
set -x
cargo test --frozen --config /tmp/commitkin-patch.toml --test message_test test_compression_quine -- --exact --format pretty --color never
