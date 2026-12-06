#!/usr/bin/env python3
"""Whole-file Shannon entropy in bits per byte (Equation (1) in the paper).
Usage: python3 entropy.py FILE [FILE ...]"""
import sys, math, collections

def entropy(data: bytes) -> float:
    if not data:
        return 0.0
    n = len(data)
    return -sum(c / n * math.log2(c / n) for c in collections.Counter(data).values())

for path in sys.argv[1:]:
    with open(path, 'rb') as f:
        print(path, round(entropy(f.read()), 3))
