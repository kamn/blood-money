# Changes

## 0.0.3 - 2026-12-27

- **Rules of your own.** `assert` and `check` below `account`, `tag` and `= QUERY`, as in ledger. An entry that breaks an `assert` is refused, and one that does not pass a `check` gets a warning.

### Install

On macOS and Linux:

```sh
curl -fsSL https://kamn.github.io/blood-money/install.sh | sh
```

On Windows, in PowerShell:

```powershell
irm https://kamn.github.io/blood-money/install.ps1 | iex
```

## 0.0.2 - 2026-12-25

Blood Money now runs on Windows.

- **A download for Windows**, on x86-64, and an installer that needs no administrator.
- **Saves are as safe there.** A program that is stopped, or a disk that is full, leaves the old journal or the new one, whole. As on other systems, that does not hold where no new file can take its place, such as while another program keeps the journal open.
- **Paths with drives.** `include` takes `C:\books\2026.ledger`, with either slash.
- **Windows PowerShell.** The mark it puts before text on standard input is passed over.

Nothing changes for journals on macOS and Linux.

### Install

On macOS and Linux:

```sh
curl -fsSL https://kamn.github.io/blood-money/install.sh | sh
```

On Windows, in PowerShell:

```powershell
irm https://kamn.github.io/blood-money/install.ps1 | iex
```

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
