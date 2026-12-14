# How to read the flate2 replay

[Commitkin](https://www.commitkin.com) runs a downstream test against both sides of a library change. This independent historical replay covers one rPGP test. The projects did not run this demo on the original pull request.

## Source mapping

- [flate2 PR 556](https://github.com/rust-lang/flate2-rs/pull/556) merged July 28, 2026. Demo base ada3a5373f132492c8bb53e5ab6c86c2db04c954 copies parent ec636bc37054d33d3390920127ddc064b7e2e1a0. Demo head ba2340e2ecf62f23a3b0b532fa612453d210065f copies the first change df5fa58a3965f1f0bd4ac7e2ddd3c62409cfbb36. Both omit upstream .github files. The src trees match their respective originals. Both diffs have stable Git patch ID 097e837af9ecf52805f6b09a825190e30d0d5b9a.
- Both manifests already declare 1.1.10. The comparison isolates the new EOF check within that development version. The PR's second commit adds tests and comments. Its merge 611363e277d104dd4e921e03aaef86f0fe563da3 is an ancestor of tag 1.1.10 at ed93d4fc60eaf876c6aded741bf992d524551930. That revision matches .cargo_vcs_info.json inside the published crate (SHA-256 6e634e2e0ebac1ee034020da1ca582e17ffe4e0f5e985823721e168928136dcb). The release retained this branch and includes later changes, including backend feature wiring.
- [rPGP issue 881](https://github.com/rpgp/rpgp/issues/881) reports the error on 1.1.10. Demo consumer 59a7adff1119798bdc14e1ed2dfe80829b087445 uses pgp 0.21.1 from 000e16ccd93caeccb6afe70028e9985820c8a5a7, parent of [rPGP PR 890](https://github.com/rpgp/rpgp/pull/890). Line 420 corresponds to line 416 in the report. The snapshot retains the original manifest, src, message_test.rs, quine.out, the public Autocrypt test key fixture, examples, benches, README and licenses. Other tests and their data are omitted.
- This is a reconstructed dependency selection. The original lock had flate2 1.1.1 and zlib-rs 0.5.0. All attempts start with the identical Cargo.lock from the fix 5681a18886f882d7f5447d5692e6c3d3432ef30a (SHA-256 01171c64ac8a5be2573c844c8ff9774e80bfbef01c09ebf8bc4771c6dd43255b), which selects flate2 1.1.10 and zlib-rs 0.6.8. Each disposable lock switches only flate2 to the extracted package. The consumer keeps default bzip2, disables flate2 defaults and requests zlib-rs. Both tested revisions enable rust-allocator and std on zlib-rs.
- The control applies only the original test diff in fix.patch. Upstream also raised the flate2 requirement from 1.1.1 to 1.1.10. The control keeps the old requirement since the selected version already satisfies both. The test now expects an IO error of kind UnexpectedEof instead of unwrapping decompression, checking for 176 bytes and then checking verification. The fixture is unchanged.

## Test selection

    cargo test --test message_test test_compression_quine -- --exact

The generated workflow uses rust:1.100.1-bookworm and adds only the inspect.sh setup hook. It records the selected path, features, package and file hashes before the runner tests in frozen mode. The runner verifies extracted contents, resolved dependencies and linkage to the test binary. Each attempt uses a fresh build. The separate control workflow runs control.sh on a disposable checkout with the same image, package digest and test filter.

The test exercises an incomplete deflate stream in this fixture. The stricter handling was intentional. No conclusions about other messages or the rest of rPGP's suite follow from this test.
