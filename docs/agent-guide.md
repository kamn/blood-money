# blood-money for agents

A journal is a plain text file of what money did. The program checks it and answers questions about it. You keep it for
the user: you add the entries, compare them with the bank, and tell the user where their money goes.

## Start

To keep books for someone new, ask what they have in each account and what they owe on the first day, what they earn, and
what they want to spend a month. Then make a file such as `money.ledger`. A new journal has to be made by hand, even if
empty, so that a slip in its name does not start another. Write the accounts and the plan into it:

```ledger money.ledger
account Assets:Checking
account Assets:Savings
    payee TO SAVINGS
account Liabilities:Card
    payee CARD PAYMENT
account Income:Salary
    payee BOSS LTD
account Expenses:Rent
    payee LANDLORD
account Expenses:Food
    payee CORNER SHOP
account Equity:Opening

~ Monthly
    Income:Salary              $-3000.00
    Expenses:Rent                $950.00
    Expenses:Food                $400.00
    Assets:Checking
```

`payee` says where `import` puts rows with that text. Also do this for transfers and card payments, or they count as
spending. The plan is for each month. Write out the income and each budget, and leave the amount of the bank account empty.

Then what there was on the first day, in `opening.txt`. Debts are negative, and `Equity:Opening` is the other side:

```ledger opening.txt
2026/11/01 * Opening
    Assets:Checking             $2000.00
    Assets:Savings              $5000.00
    Liabilities:Card            $-300.00
    Equity:Opening
```

The bank's file, `november.csv`, and what its columns are, in `bank.rules`:

```csv november.csv
Date,Description,Amount,Balance
02/11/2026,LANDLORD,-950.00,1050.00
03/11/2026,CORNER SHOP 0117,-54.10,995.90
15/11/2026,CARD PAYMENT,-300.00,695.90
25/11/2026,BOSS LTD SALARY,3000.00,3695.90
27/11/2026,TO SAVINGS,-500.00,3195.90
```

```rules bank.rules
account Assets:Checking
columns date, payee, amount, _
skip 1
date-format %d/%m/%Y
currency $
```

Now save them, and see that the books agree with the bank. After that, you can answer:

```sh
export BLOOD_MONEY_FILE=money.ledger
blood-money add --json < opening.txt
blood-money import november.csv --rules bank.rules --dry-run --json
blood-money import november.csv --rules bank.rules --json
blood-money reconcile november.csv --rules bank.rules --balance 3195.90 -e 2026/12/01 --json
blood-money incomestatement -p 2026/11 --json
```

On Windows, that is for Git Bash. PowerShell has no `<`: set `$env:BLOOD_MONEY_FILE = "money.ledger"`, and take text in
with `cmd /c "blood-money add --json < opening.txt"`. Where this guide says `< /dev/null`, that is `< NUL` there. A save
also makes an empty file such as `.money.ledger.blood-money-lock` beside the journal. Leave it there.

## Every month

1. **Import** the bank's file with `--dry-run`. If you already wrote down some of that month yourself, reconcile first and `correct` wrong amounts, or a row comes in beside the wrong entry. If rows went to `Expenses:Unknown`, add `payee` lines to the accounts, and only then import.
2. **Reconcile** with the closing balance of the statement. Put right what differs, until it says `"agrees":true`.
3. **Check**, and look at what is odd.
4. **Lock** the month, once every account that has a statement agrees. Ask the user the first time, as only they open it again.
5. **Tell the user** where the money went, what is left of each budget, and what you could not explain.

## Rules

1. Save entries with `add`, `import` and `correct`. They check the whole journal first, and save all or nothing.
   Do not edit saved entries by hand, but for one just saved by mistake (rule 4). Other lines, such as `account NAME`
   and plans, are yours to write into the file. Line numbers change when you do, so look them up again.
2. Read answers with `--json`. Quantities are text, so that no digit is lost.
3. Exit status 0 means it worked. Anything else means nothing was saved. `blood-money COMMAND --help` lists the options of a command.
4. Look at `new_accounts` and `warnings` in the answer. The entry is saved, but a new name may be a typo, and a
   warning tells what looks odd. If it is right, leave it. If it is wrong, and you just saved it, take it out of the
   file: from its `line` to the next empty line. Then run `accounts`, which fails if the journal is no longer right.
   An older mistake stays, and is put right with `correct`.
5. Do not invent an entry to make totals agree. Say what does not agree.
6. Take the date in `-e` as the first day that is not included: March ends with `-e 2024/04/01`.
7. "This month" and "today" come from the computer's clock. Name the month with `-p 2026/11`, or the day with `--now 2026/12/01`.

## An entry

```ledger
2024/03/04 * (1042) Corner Shop    ; a note
    ; Receipt: 2024-117
    Expenses:Food                 $45.10
    Assets:Checking
```

- At least two spaces between the account and the amount. The amounts add up to zero; one may be left out.
- Accounts start with Assets, Liabilities, Equity, Income or Expenses. Income is negative, and so are debts.
- Bought with a card: `Liabilities:Card` in place of `Assets:Checking`. It is spent on that day. Paying the card later is a transfer.
- `*` means cleared: the bank has it. Leave it out of what you add yourself, and `reconcile` puts it there. `!` means pending. It may also stand before one account. `(1042)` is a code. `; Receipt: 2024-117` is a tag, for any data of your own.
- Another currency needs its price: `100 EUR @ $1.09`, or `100 EUR @@ $109.00` for all of it.
- `; File: receipts/march.pdf` links a file, looked for next to the journal. If it is not there, a warning says so.

## Read

| To know | Command |
|---|---|
| Where the money went in a month | `incomestatement -p 2024/03 --json` |
| Income and expenses, month by month | `incomestatement -M --json` |
| What is left of each budget, with what is left from before | `envelopes -p 2024/03 --json` |
| What was planned for a month, and what it came to | `budget -p 2024/03 --json` |
| What someone is worth at the end of March, in dollars | `balancesheet -e 2024/04/01 -X '$' --json` |
| What accounts will hold, if all goes as planned | `balancesheet -M --forecast 2025/01/01 --json` |
| What each account holds | `balance --json` |
| The entries of an account, with file and line | `register Expenses:Food --json` |
| Where cash came from and went | `cashflow -M --json` |
| Totals by what a tag says | `balance Expenses --pivot Project --json` |
| What was sold, and the gain | `gains -p 2024 --json` |
| Which accounts exist | `accounts` |

- Limit any of them with `-b DATE`, `-e DATE`, `-p "last month"`, part of an account name, `@payee` or `%tag`.
- With shares or other currencies, `-B` shows what they cost, and `-V` or `-X '$'` what they are worth now. `budget` and `envelopes` only take `-B`.
- `balancesheet` and `incomestatement` show debts and income above zero; `balance`, `register` and entries show them below.
- `cashflow` also has the opening balances, as money that came in. To see spending, use `incomestatement`.

## Ask in SQL

When no report answers it, `sql` takes one `select` over the table `postings`, a row for each posting:

```
blood-money sql "select payee, sum(amount) from postings where account like 'Expenses:%' group by payee order by 2 desc limit 5" -X '$' --json
```

- Columns: `date` ('2024-03-01'), `year`, `month` ('2024-03'), `payee`, `code`, `state`, `account`, `amount`, `quantity`,
  `commodity`, `note`, `file`, `line`, and `tag('name')` for a tag. What is missing is null.
- `where`, `group by`, `having`, `order by`, `limit`, `distinct`, and `sum count min max avg abs round lower upper substr` work
  as in SQLite, but exactly. There are no joins and no subqueries, and nothing can be written.
- `sum(amount)` keeps commodities apart, so `100 EUR` and `$109` do not sort as one. `-X '$'` turns all into dollars.
- A transfer or a share purchase is not spending: ask for `Expenses:%`.
- `-b`, `-e`, `-p`, `-C`, `-V`, `-X` and `-B` choose the postings and what they are worth.

## Write

**Add.** `add --json` reads entries from standard input. `--dry-run` only checks them. Sending the same entry
again is safe: it is not saved twice. The answer has `added` with the line of each entry, and `new_accounts`.

**Import.** `import bank.csv --rules bank.rules --json` saves only what is new, so files may overlap. The same amount twice
in one file is two entries. They are marked as cleared, as the bank has them. In the rules:

- `account`: which account the file is of.
- `columns`: `date`, `payee`, `amount`, or `debit` and `credit`, `code`, `note`, and `_` for one that you do not need. Without this line, the heading of the file says it.
- `skip 1` leaves out a heading. `separator ;` or `separator tab`, if it is not a comma. `decimal-comma` for `1.234,50`.
- `date-format %d/%m/%Y`, `currency EUR`, and `invert` if spending is above zero, as in many card files.

An account takes the rows that its `payee` lines name, by part of their text. The rest goes to `Expenses:Unknown`, or
`Income:Unknown`; if you already saved such rows, `correct` them. `held_back` lists rows that look like an entry already
there. Leave them, or `add` those that are something else.

**Correct.** `correct 45 --json` reverses the entry on line 45 of the journal, any line of it, and adds the entries on
standard input in its place. To only reverse it, as for one that was entered twice, end the command with `< /dev/null`. The
wrong entry stays, so that anyone can see what happened. The reversal has the day of what replaces it, or else of the wrong entry.

**Reconcile.** `reconcile bank.csv --rules bank.rules --balance 4210.00 -e 2024/04/01 --json` compares the
account with the bank's file and its closing balance. A debt is negative. If all agrees, it marks what the bank
has as cleared. If not, it changes nothing and gives the `difference`:

- `only_at_bank`: import these, or `add` them.
- `only_in_journal`: cheques on their way, or mistakes. Entered twice: `correct LINE < /dev/null`.
- The same payee in both, with another amount: `correct` the entry to what the bank has.
- Both lists empty: the `--balance` is wrong, or the opening balance.
- `earlier_assumed`: how many entries before the file count as being at the bank, as none is cleared yet.
- `corrected_later`: how many corrections are dated after the end. They count here, but `balance -e` does not have them.

Without a file, all entries not yet cleared must add up to the balance.

**Check.** `check --json` lists what looks odd in the whole journal, with the same `warnings`: `odd-date`,
`large-amount`, `possible-repeat`, `similar-account`, `missing-file`, `check-failed` for a rule of the user, and `no-rate` for an
exchange that does not say its rate.
When you add a sale, there is also `which-shares`.
These are questions, not errors.

**Lock.** `lock 2024/03/31` closes the books through that day, once a month is reconciled or taxes are filed.
Then nothing up to that day can be added, and you must not take anything out. To correct an old mistake, date what replaces
it after the lock. The old month keeps showing the mistake, so tell the user. `import` puts such rows in `held_back`, with
`locked`. Only the user opens the books again.

**Close.** `close -p 2024` prints the year-end entry. Give it to `add`.

## Plans

`~ Monthly` entries are the plan for `envelopes`, `budget` and `--forecast`. A plan is for the first day of the month.
Each amount above zero is a budget:

```ledger
~ Monthly
    Expenses:Food                 $400
    Assets:Checking
```

- `envelopes` gives $400 to food each month, and what is left goes on to the next. It shows what was left or overspent
  `before`, what was `added` and `spent`, and what is `left`. `spent_without_envelope` is what no envelope covers.
- `budget` compares one month, and nothing goes on to the next. Use it for a fixed limit, "at most $400 a month", and
  `envelopes` if what is saved in one month may be spent in the next. An account below counts for the one above:
  `Expenses:Food:Coffee` for `Expenses:Food`.
- `--forecast DAY` adds the plans after the last entry, up to that day, which is not included: for the end of January, give
  February 1. None of it is saved. If a month is under way, a `note` says that the rest of it is not in the forecast.
  What nobody planned, such as electricity, paying off the card or saving, is not there either: tell the user.

## Accounts

```ledger
account Assets:Checking
    open 2024/01/15
    close 2025/06/30
    commodity $, EUR
    note type: cash
```

All of these can be left out. An entry before the first day, after the last or in another commodity is then an error,
also for the accounts below it. `note type:` says what an account is, if its name does not: asset, liability, equity,
income, expense, or cash, which `cashflow` is about. Without it, that is assets with a name such as Checking, Savings or Cash.

## Asserts and checks

The user can have rules of their own, which the journal keeps. With `assert`, an entry that breaks one is refused. With
`check`, it is saved, and `add` and `check` have a `check-failed` in `warnings`:

```ledger
account Expenses:Travel
    assert has_tag("Receipt")
= /^Expenses:Eating Out/
    check amount < 100
tag Receipt
    assert value =~ /^[0-9]+-[0-9]+$/
```

- Below `account`, it is about that account alone. Below `= /^NAME/`, also about the accounts below it. Below `tag`, `value` is what the tag says.
- Write it as after `--limit`: `amount`, `account`, `payee`, `note`, `code`, `date`, `has_tag("NAME")`, `tag("NAME")`, with `and`, `or`, `not`.
- It is asked of the entries below it in the file. For all entries, put it at the top. For new ones only, put it at the end.
- Use `check` for what the bank's file cannot have, such as a receipt. One row that breaks an `assert` stops the whole `import`.
- What `correct` took back is not asked, nor is what takes it back.
- Do not take out or change a rule to get an entry in. Ask the user.

## Shares

Buy with a price: `10 ABC @ $5.00`. When some are sold, say which, or there is no gain. `add --sell oldest --json` picks
them, and also takes `newest`, `cheapest` and `dearest`. Ask the user which one, once, as taxes depend on it. Give it the
sale and the gain without an amount:

```ledger sale
2024/05/02 Broker
    Assets:Broker                 -4 ABC @ $7.00
    Assets:Checking               $28.00
    Income:Gains
```

It saves what each of them cost and when it was bought: `-4 ABC {$5.00} [2024/01/01] @ $7.00`. You can write that yourself, too.
`gains` lists the sales, and says which shares were held for over a year. It knows no tax rules, and does not count fees
unless they are in the price.

`-X '$'` uses the last price in the journal, also one from a purchase or a sale. To set another, write a line into the file, or into a copy of it if it is only a question of "what if":

```ledger
P 2024/05/31 ABC $8.00
```

## Time

```ledger
i 2024/03/04 09:00 Work:Garden  Dug a hole
o 2024/03/04 10:30
```

This is 1.50h in `Work:Garden`, for all reports. If several run at once, `o` names the account that ends. You write these lines into the file.

## Errors

With `--json`, each error is one line of JSON on standard error:

```
{"error":{"code":"unbalanced","message":"…","hint":"…","file":"/books/2024.ledger","line":12,"context":"…"}}
```

Go by `code`; the words may change. Lines with `warning` or `note` are not errors.

| Code | What to do |
|---|---|
| `unbalanced` | Make the amounts add up to zero |
| `bad-date`, `bad-amount`, `unknown-directive` | Correct that line |
| `unknown-account`, `unknown-commodity`, `unknown-payee`, `unknown-tag` | Correct the name, or declare it, if the user wants a new one |
| `two-empty-amounts` | Only one amount of an entry may be left out |
| `bad-price` | Correct the price on that line |
| `bad-query` | Correct the SQL where the message says |
| `mixed-commodities` | Group by commodity, or use `-X COMMODITY` |
| `bad-expression` | Correct the text after `--limit` or `expr` |
| `not-supported` | A ledger feature that is not in blood-money. Ask the user before you take the line out |
| `not-an-entry` | `add` only takes dated entries. Lines such as `account NAME` go into the file itself |
| `no-json` | This command has no JSON answer: leave out `--json` |
| `assertion-failed` | The entry breaks a rule of the user. Correct the entry, or ask the user. See Asserts and checks |
| `balance-assertion` | Look for a missing, repeated or wrong entry before that line |
| `does-not-reconcile` | See Reconcile |
| `repeated-entry` | It is there already; if it happened twice, give one a code |
| `locked` | The books are closed through that day: use a later date, or ask the user |
| `no-postings` | A dated line with nothing below it, such as beancount's `open`. See Accounts |
| `account-closed`, `wrong-commodity` | It goes against what is below that `account`. Correct the entry, or ask the user |
| `not-enough-shares` | A purchase is missing or has no price. For a short sale, leave out `--sell` |
| `unknown-shares` | An earlier sale does not say which shares went. `correct` it first |
| `no-rate` | Write the rate or the total, `100 EUR @ $1.09` or `@@ $109.00`, from the receipt. Do not work it out from the amounts |
| `no-input` | Nothing came on standard input for 10 seconds. Give the entries there, or `< /dev/null` for none |
| `already-corrected` | Correct the entry that replaced it |
| `no-journal`, `unknown-command`, `unknown-option` | See the message |
| `file` | The message names the file. A new journal has to be made first, even if empty |
| `other` | See the message. Mistakes in `bank.rules` are here, too |
