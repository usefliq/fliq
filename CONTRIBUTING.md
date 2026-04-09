# Contributing to Fliq

First of all, namaste. You found the repo, you read the README, and somehow you are still here. That is already more than most people do. We respect that.

---

## Before You Do Anything

Have you opened an issue first?

No? Close the PR. Open an issue. Come back.

Yes? Okay. Continue reading.

---

## The Golden Rules

1. **Your wallet is your identity. Your commit history is your resume.** Write code you would be proud to sign with your keypair.

2. **If it works on your machine and nowhere else, it does not work.** "Works on my machine" is not a valid argument on this repo. We are building decentralized software, not shipping your laptop.

3. **No `unwrap()` in production code.** Every time you call `unwrap()` in Rust without a comment explaining why it is safe, a GST filing gets rejected somewhere in Bengaluru.

4. **Test your code.** We know. We know. You are busy. The deadline is tomorrow. The client is asking on WhatsApp at 11pm. Write the test anyway. Future you will light a diya for present you.

5. **Commit messages are not diary entries.** `fix stuff`, `ok now it works`, `final`, `final2`, `ACTUAL FINAL` are not commit messages. They are confessions.

---

## Setting Up Locally

```bash
git clone https://github.com/usefliq/fliq
cd fliq
cargo build
```

If `cargo build` fails, do not panic. Read the error. Rust errors are famously long but also famously correct. The compiler is not your enemy. It is the strict professor you hated in college who was right about everything.

---

## Branch Naming

Please name your branches like a human who knows what they are doing:

| Good | Bad |
|---|---|
| `feat/solana-pay-invoice` | `my-branch` |
| `fix/ipfs-cid-encoding` | `test123` |
| `chore/update-helius-sdk` | `arjuns-changes` |
| `docs/sdk-quickstart` | `plsfixthis` |

Your name is not a feature. Your name belongs in the git log, not the branch name.

---

## Pull Requests

A good PR has:

- A title that explains what changed, not what you did (`Add GST invoice generation`, not `I added the GST thing`)
- A description with context, not just `see title`
- Tests, or a very convincing explanation of why tests are impossible here (they are never impossible)
- No commented-out code. Delete it. That is what git history is for.
- No `console.log` or `dbg!` left in. We have all done it. We have all been caught. Do not be caught.

A bad PR gets a review comment. A really bad PR gets a review comment and a question. A catastrophically bad PR gets linked in the team chat with no further comment, which is somehow worse.

---

## Code Style

**Rust:** Run `cargo fmt` and `cargo clippy` before pushing. If clippy yells at you, listen to it. Clippy has never been wrong about anything.

**TypeScript / React Native:** Run `eslint` and `prettier`. Tabs vs spaces is not a debate we are having here. The config decides. Respect the config.

**Commit before you format.** So your diff does not look like you rewrote the entire file when you changed one line.

---

## What We Will Happily Accept

- Bug fixes with a test that proves the bug existed
- Performance improvements with before/after numbers
- Documentation that is actually readable by a human being
- India-specific compliance improvements (GST edge cases, TDS rules, FEMA updates) — this is where you can really shine
- New CLI commands that make the terminal workflow smoother
- SDK improvements that make other developers' lives easier

---

## What We Will Not Accept

- Code that only works when Mercury is in retrograde
- A Solana program that has not been audited and touches real money
- Dependencies that were last updated when Manmohan Singh was PM
- Breaking changes with no migration path and a PR description that says `should be fine`
- AI-generated code that the author clearly did not read before submitting (we can tell, and so can the compiler)

---

## Reporting Bugs

Open an issue. Include:

1. What you expected to happen
2. What actually happened
3. Steps to reproduce (if your steps are "I just ran it", we will close the issue)
4. Your OS, Rust version, Node version, Solana CLI version
5. Relevant logs, not a screenshot of your terminal at 3am

Do not open an issue saying "it's broken." Everything is broken. Be specific.

---

## Security Vulnerabilities

Do **not** open a public issue for security vulnerabilities. Email us directly. We will respond. We will fix it. We will credit you if you want credit.

If you find a critical vulnerability and post it publicly without warning us first, we will be sad. Very sad. On-chain levels of sad.

---

## First Time Contributors

Welcome. Seriously. Look for issues tagged `good first issue`. They are real issues, not fake busywork. Pick one, comment that you are working on it so nobody doubles up, and open a draft PR early. We give feedback on drafts. We will not bite.

If you are stuck, open a discussion. There are no stupid questions, only questions that could have been answered by reading the error message more carefully, but we will help anyway.

---

## A Note on Timezones

Most of us are in IST. If you open a PR at 2am IST and it is not reviewed by 9am IST, we were sleeping. We will get to it. Please do not ping. The pings go to the same phone that WhatsApp client messages go to. We need at least one inbox to be calm.

---

## Recognition

Every merged contributor gets added to the README. If you make a significant contribution, you get a shoutout in the release notes. If you fix something we had given up on, you get mentioned in the commit message in a way that will live in the git log forever, which is the closest thing to immortality that open source offers.

---

## Code of Conduct

Be decent. That is it. Treat other contributors the way you would want to be treated if you had just submitted a PR that the compiler was destroying in front of everyone. With patience. With kindness. With one helpful comment at a time.

We are all just trying to get paid faster and file GST without crying.

---

*Thanks for contributing to Fliq. Now go build something.*