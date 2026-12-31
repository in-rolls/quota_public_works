"""Verify both directions of the R margin test with preclink."""

from pathlib import Path

import pandas as pd
from preclink.filter import MarginFilter


def selected(frame, left, right, best, second, threshold):
    """Only the top two distinct candidates affect MarginFilter."""
    pairs = pd.DataFrame(
        {
            "left_index": frame[left],
            "right_index": frame[right],
            "score": -best,
        }
    )
    other = pairs.copy()
    other["score"] = -second
    alternative = "runner_up" if left == "gp" else "reverse_second"
    other["right_index"] = frame[alternative]
    candidates = pd.concat([pairs, other], ignore_index=True)
    return MarginFilter(threshold).filter(candidates)


def verify():
    """Check complete pairs rather than agreement on the sample size."""
    x = pd.read_csv(
        Path(__file__).parent / "results" / "candidates.csv",
        float_precision="round_trip",
    )
    y = x.drop_duplicates("state_key")
    for cutoff, label in [(0.01, "clear"), (0.02, "wide")]:
        forward = selected(
            x, "gp", "state_key", x.distance, x.distance + x.margin, cutoff
        )
        reverse = selected(
            y,
            "state_key",
            "reverse_gp",
            y.reverse_best,
            y.reverse_best + y.reverse_margin,
            cutoff,
        )
        back = set(zip(reverse.right_index, reverse.left_index))
        front = set(zip(forward.left_index, forward.right_index))
        eligible = x[(x.distance < 0.1) & x.numeric_ok]
        actual = front & back & set(zip(eligible.gp, eligible.state_key))
        expected = x[x[label]]
        reference = set(zip(expected.gp, expected.state_key))
        assert actual == reference, actual ^ reference
        print(label, len(actual))


if __name__ == "__main__":
    verify()
