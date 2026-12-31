# Chronological tree layouts, Section 4.2

This companion reproduces the multi-agent study in Sections 4.2–4.6. The data are simulated. The width-only baseline in Section 4.1 comes from the separate archive cited in the paper.

## Reproduce

Use CPython 3.12 and g++ with C++17 support. No Python packages are required. From this directory run

    python3 sample.py
    python3 summarize.py
    python3 verify.py
    python3 worked.py

The first two commands regenerate the three included CSV files. Verification uses a slower, independent enumeration. The last command recreates both assignments for Figure 9 and all six layouts for Figures 11 and 12. SHA256SUMS lists the hashes of the supplied files.

## Design

For each message count n in {8, 12, 16, 20}, the tree random stream uses seed 20261230 + n. Every message after A independently picks a uniform earlier parent. The 5,000 draws at each size use replacement. Each tree is used once for each replying agent count k in {2, 3, 5}. A coordinator sends only A. For each k, a separate generator with seed 100000 + 100n + k assigns all other messages independent uniform labels 1 through k, redrawing the entire assignment until every label occurs. The k conditions share the same trees, so the 60,000 cases are paired by tree, not independent observations. The design does not model conversational intent, topic clustering, or a specific application.

For each tree, orders.cpp fixes the final message's path first at every ancestor. It tests every permutation of the other children in each list. The first child inherits the column. Other children take the leftmost empty columns. W adds the rightmost occupied column number over all message rows including the leaf row that releases a column. D sums the absolute horizontal differences of consecutive contributions for each sender. A forward pass through possible W values retains a pair only when D sets a strictly smaller record. This yields all nondominated pairs, including those a linear score might skip. The implementation checks the order count against the product of factorials of the free child counts. Each case gets one vote regardless of its order count.

## Data dictionary

- frontiers.csv contains one record per case. Read parents and senders as strings. Letters denote chronological message positions A through T. A hyphen denotes the root. Each later character in parents identifies the earlier parent. The first character of senders is 0. The field orders is the number of legal layouts. The final field lists efficient W:D pairs in increasing width. Multiple entries indicate a conflict.
- summary.csv reports group sizes, counts of layouts evaluated with senders, conflict frequency, and the mean and median width cost and displacement saving among conflicts only. Maximum values and cost_one are also conditional. three_or_more counts cases with at least three efficient pairs. The two baseline means include all cases.
- weights.csv gives means over all cases in each row's group. The numeric weights minimize W + weight times D. Ties use smaller W and then smaller D. The D row minimizes D first and then W. Changes compare each optimum with weight zero. changed counts cases with strictly higher W.
- verify.py checks every case with 8 or 12 messages and trials 1–100 for each of 16 and 20 messages, using independent Python row assignments. It checks all efficient pairs, order counts, the lower bound and peak invariance.
