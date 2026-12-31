# Minimizing Cumulative Width in Chronological Tree Layouts

**[Read the paper](chronological-tree-layouts.pdf)** · [View the results](multi-agent-layout-results.png) · [Inspect the Lean proofs](ChronologicalLayouts.lean)

In a chronological conversation, each message occupies a fixed row. Replies to the same parent can receive their columns in different orders. This study asks how much space the diagram needs and whether a compact diagram can also keep successive messages from the same agent close together.

The largest row width is invariant under the column reuse rules. The sum of the row widths can change. In 39,142 of 60,000 simulated cases, no layout minimized both the width sum and the total horizontal displacement of successive messages by each sender. These frequencies describe the sampling model in Section 4. They do not measure reading performance.

![Simulation results by message count, agent count and displacement weight](multi-agent-layout-results.png)

## Research materials

| Paper reference | Files | Contents |
| --- | --- | --- |
| S1 | [Earlier report](layout-monograph.pdf) | Mathematical background and proofs |
| S2 and S3 | [Layout benchmarks](layout-benchmarks.zip) | Python model, baseline, long conversations, source data and third-party notices |
| S4 | [Experiment guide](EXPERIMENT.md) · [Results](summary.csv) · [Weighted comparisons](weights.csv) | Multi-agent study with 60,000 simulated cases |
| S5 | [Lean source](ChronologicalLayouts.lean) | Formal checks of selected mathematical results |

## Reproduce the multi-agent study

The files from the multi-agent study archive cited in the paper are provided directly in this repository. For a complete download, use GitHub’s **Code** menu and select **Download ZIP**. Run the following commands from the extracted directory with Python 3.12 and Lean 4.12.0. The summary script regenerates the two summary tables.

```sh
python3 worked.py
python3 summarize.py
python3 verify.py
lean ChronologicalLayouts.lean
```

To regenerate the simulated cases, run `python3 sample.py` before the summary script. This requires a C++17 compiler. See the [experiment guide](EXPERIMENT.md) for sampling and validation details. The earlier benchmarks are packaged separately to preserve their original folder structure and license files.

The formal proofs use explicit row properties and example formulas. They cover selected mathematical results. They do not certify the simulation programs.

## Contributions and software

The author selected and refined the research question and edited the exposition. The mathematical exploration and computational work were AI-led. Astra 6.3 assisted with the manuscript. ChatGPT implemented and checked the multi-agent simulations and developed the Lean proofs. The paper explains the scope of verification and individual contributions.

The benchmark incorporates software by Anton Geraschenko and other upstream contributors. Original notices are retained in the clauctl license and renderdag license inside the benchmark archive. The project files in this repository are an anonymous review copy.
