default:
  just --list

build:
  cargo build

check:
  cargo check

test:
  cargo test

fmt:
  cargo fmt --all

lint:
  cargo clippy --all-targets --all-features

clean:
  cargo clean

sdk:
  cd sdk && pnpm build

mobile:
  cd mobile && pnpm start
