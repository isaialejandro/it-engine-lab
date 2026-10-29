# IT Engine Lab — behavioural eval suite

Cases for `claude plugin eval` (Claude Code 2.1.269+). Each directory is one case: `prompt.md` (the
user's message plus run limits) and `graders/*.md` (pass/fail checks). Every case runs with and without
the harness so the report shows what the harness adds (`Δ`).

```bash
claude plugin eval . --tag smoke --runs 1 --ablation none --max-cost-usd 1     # quick
claude plugin eval . --allow-tools Write Edit -j 4 --threshold 0.8 --max-cost-usd 15   # release (≈ $12)
```

What each case measures, the latest baseline, and how to write new cases: [`docs/TESTING.md`](../docs/TESTING.md).
`results/` is written by each run and is gitignored.
