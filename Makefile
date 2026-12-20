.PHONY: help verify build test smoke

help:
	@echo "After npm ci, run make verify (build, test and package smoke) or make build, test or smoke."

verify: test smoke

build:
	npm run clean
	npm run build

test:
	shasum -a 256 -c tests/fixtures/SHA256SUMS
	npm run test:coverage

smoke: build
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	archive=$$(npm pack --silent --pack-destination "$$tmp"); \
	tar -xOf "$$tmp/$$archive" package/LICENSE | cmp LICENSE -; \
	npm install --prefix "$$tmp" --offline --ignore-scripts --no-audit --no-fund "$$tmp/$$archive"; \
	node -e 'for (const pkg of [require("./package-lock.json").packages[""], require(process.argv[1])]) if (pkg.license !== "Apache-2.0") throw Error("Unexpected SDK license")' "$$tmp/node_modules/@ohpp/sdk/package.json"; \
	printf '%s\n' 'import { OhppRequesterClient } from "@ohpp/sdk";' \
	  'import { ohppCallbackMiddleware } from "@ohpp/sdk/express";' \
	  'if ([OhppRequesterClient, ohppCallbackMiddleware].some(value => typeof value !== "function")) throw Error("Invalid SDK exports");' > "$$tmp/check.mjs"; \
	node "$$tmp/check.mjs" && echo "Packed SDK imports passed"
