<p align="center"><img src="docs/money.jpg" width="640" alt="A banknote with a pool of blood on it"></p>

# blood-money

[![BloodPkg](https://bloodpkg.org/badge/kamn/blood-money.svg)](https://bloodpkg.org/pkg/kamn/blood-money/)

Track your money in one text file. blood-money is a fast command-line ledger that your AI agent can run by itself:
it adds each entry, checks it before it is saved, and tells you where your money goes.

[Website](https://kamn.github.io/blood-money/) · [Guide for agents](docs/agent-guide.md) · [Changes](CHANGELOG.md)

## Install

```sh
curl -fsSL https://kamn.github.io/blood-money/install.sh | sh
```

For macOS and Linux. It puts one file in `~/.local/bin`; run it again to update. On Windows, in PowerShell:

```powershell
irm https://kamn.github.io/blood-money/install.ps1 | iex
```

This puts it in `%LOCALAPPDATA%\Programs\blood-money`, for you only and without an administrator, and adds that folder to
your Path. The first save makes an empty file such as `.money.ledger.blood-money-lock` beside the journal. Leave it
there, and leave it out of git.

## Give it to your agent

> Run "blood-money guide", then track my money.

The guide is built into the program. Commands answer in JSON with `--json`, and each error has a code, a line number and a hint.

## Or use it yourself

The journal is plain text, so you can read it, edit it, and keep it in git:

```ledger
~ Monthly
    Expenses:Food        $400
    Expenses:Eating Out  $100
    Assets:Checking

2026/12/01 Opening balance
    Assets:Checking   $2100.00
    Assets:Savings    $5000.00
    Equity:Opening

2026/12/01 Landlord
    Expenses:Rent      $950.00
    Assets:Checking

2026/12/04 Corner Shop
    Expenses:Food       $54.10
    Assets:Checking
```

Add an entry, and see what is left of each budget:

```console
$ export BLOOD_MONEY_FILE=money.ledger
$ blood-money add < lunch.txt
Added 2026/12/05 Lunch with Ana (line 19)
New account: Expenses:Eating Out
$ blood-money envelopes -p 2026/12
Envelopes, 2026-12
                     Before    Added   Spent     Left
Expenses:Eating Out       0  $100.00  $18.40   $81.60
Expenses:Food             0  $400.00  $54.10  $345.90
Total                     0  $500.00  $72.50  $427.50
Spent without an envelope: $950.00
```

A wrong entry is refused, and the file stays as it was:

```console
$ blood-money add < coffee.txt
Nothing was added.
"money.ledger", line 25:
> 2026/12/06 Coffee
>     Expenses:Food  $4.00
>     Assets:Checking  $4.00
Error: The entry does not balance: its amounts add up to $8.00
```

## What it does

| To | Use |
|---|---|
| See where your money goes | `balance`, `register`, `incomestatement`, `balancesheet`, `cashflow` |
| Plan | `budget`, `envelopes`, `--forecast` |
| Take in the bank's file, and compare with it | `import`, `reconcile` |
| Have rules of your own, such as a receipt for each trip | `assert` and `check` in the journal |
| Correct a mistake, and close a month | `correct`, `lock` |
| Follow shares and currencies | `gains`, `prices`, `-X '$'` |
| Ask anything else | `sql` |

`blood-money --help` lists every command, and `blood-money COMMAND --help` its options.

Saving is all or nothing: if the computer crashes in the middle, you have the old file or the new one. Several agents can use one journal at once.

## Speed

1,000,000 transactions, 125 MB of text, one core of an Apple M3 Pro:

| | Balance | Register |
|---|---|---|
| **blood-money** | **0.43 s** | **0.73 s** |
| rustledger | 1.0 s | 1.3 s |
| ledger | 5.0 s | 99 s |
| hledger | 15.6 s | 34 s |
| beancount | 67 s | |

Best runs, December 2026, caches off: ledger 3.4.1, hledger 2.0.1, beancount 3.2.3, rustledger 0.25.0. blood-money used 370 MB of memory.

## Format

It reads ledger format. Most everyday journals work as they are; an unknown directive is an error, not passed over.

## Build it

It is written in [Blood](https://blood-lang.org). With version 0.0.28 of that, and Clang 16 or later:

```sh
blood pkg fetch
blood build money.main -o blood-money
```

`blood test` runs our tests. They also check how saving works, in every order of steps, with Blood's model checker.
To try the built program from outside: `blood build whole.main -o whole && ./whole ./blood-money`.

MIT, see [LICENSE](LICENSE).
