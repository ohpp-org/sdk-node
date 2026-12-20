# Contributing to the Node SDK

Keep the SDK usable by unrelated Requesters. Application policy belongs in the calling service. For a bug, start with a failing test in `tests/unit`. Use `tests/integration` for behaviour that needs the local HTTP connection. Run `npm ci` and `make verify` at the root. Include the observable change and verification result in your pull request.

Use synthetic examples. Remove customer data, tokens and credentials from reports. Follow the [organisation contribution guide](https://github.com/ohpp-org/.github/blob/main/CONTRIBUTING.md) and [report vulnerabilities privately](https://github.com/ohpp-org/.github/blob/main/SECURITY.md).

## Sync the signed example

The [public protocol example](https://github.com/itsrobbie/open-human-participation-protocol/blob/99c04b928c0cf902843085ac4b69a419b4788241/docs/04-specification/examples/device-attestation.json) is the source of `tests/fixtures/device-attestation.json`. Copy the exact bytes from a reviewed protocol commit. Keep the revision below and the source link in sync.

```sh
revision=99c04b928c0cf902843085ac4b69a419b4788241
(
  fixture=tests/fixtures/device-attestation.json
  tmp=$(mktemp "$fixture.XXXXXX") || exit 1
  trap 'rm -f "$tmp"' EXIT
  git -C "$PROTOCOL_CHECKOUT" show "$revision:docs/04-specification/examples/device-attestation.json" > "$tmp" &&
  mv "$tmp" "$fixture" &&
  shasum -a 256 "$fixture" > tests/fixtures/SHA256SUMS
) &&
make verify
```

Only maintainers updating the example need to set `PROTOCOL_CHECKOUT` to a protocol checkout. Review the source diff and checksum together.
