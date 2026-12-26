# Changes

## 0.0.1 - 2026-12-25

The first release: track your money in one text file, by hand or with your AI agent.

### What is in it

- **Entries that are checked first.** `add` refuses an entry that does not balance, and the file stays as it was. `correct` takes an entry back, and `lock` closes a month.
- **For agents.** The guide is built in (`blood-money guide`), commands answer in JSON with `--json`, and each error has a code, a line number and a hint. Several agents can use one journal at once.
- **Reports.** `balance`, `register`, `incomestatement`, `balancesheet` and `cashflow`, by month or any other period.
- **Plans.** `budget`, `envelopes` and `--forecast`.
- **The bank.** `import` takes in its file, and `reconcile` compares the journal with it.
- **Shares and currencies.** `gains`, `prices` and `-X`.
- **Anything else.** `sql` answers questions about the postings.
- **Fast.** The balance of 1,000,000 transactions takes 0.43 s and 370 MB of memory on an Apple M3 Pro.

It reads ledger format. An unknown directive is an error, not passed over.

### Install

```sh
curl -fsSL https://kamn.github.io/blood-money/install.sh | sh
```

For macOS and Linux, on ARM and x86-64. There is no download for Windows yet.
