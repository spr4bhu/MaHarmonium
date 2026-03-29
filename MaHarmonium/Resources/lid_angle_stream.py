#!/usr/bin/env python3
"""
Streaming lid angle reader for MaHarmonium.
Prints the lid angle at ~30Hz for low-latency hinge tracking.
Currently unused by the Swift app (uses one-shot reads instead),
but available for future optimization.

Requires: pip install pybooklid
"""

import time
import sys

try:
    from pybooklid import read_lid_angle
except ImportError:
    print("ERROR: pybooklid not installed. Run: pip install pybooklid", file=sys.stderr)
    sys.exit(1)

INTERVAL = 1.0 / 30.0  # 30 Hz

if __name__ == "__main__":
    try:
        while True:
            angle = read_lid_angle()
            print(angle, flush=True)
            time.sleep(INTERVAL)
    except KeyboardInterrupt:
        pass
