#!/usr/bin/env python3
"""Löser korta numeriska PIN-koder hashade med SHA-1(MD5(pin)) som råa bytes.

Användning:
    python3 crack-pin2.py <40-teckens-sha1-hex-hash> [pin-längd]
"""

import hashlib
import re
import sys
import time


def sha1_of_md5_raw(candidate: str) -> str:
    """Beräknar SHA-1 på MD5-digesten i råa bytes (motsvarar CryptoJS WordArray)."""
    md5_digest = hashlib.md5(candidate.encode("utf-8")).digest()
    return hashlib.sha1(md5_digest).hexdigest()


def crack_pin(target_hash: str, length: int = 6) -> str | None:
    """Testar alla numeriska PIN-koder med given längd mot target_hash."""
    total = 10 ** length
    start = time.perf_counter()

    for num in range(total):
        pin = f"{num:0{length}d}"
        if sha1_of_md5_raw(pin) == target_hash:
            elapsed = time.perf_counter() - start
            print(f"[+] Hittade PIN: {pin} (efter {num + 1} försök på {elapsed:.2f} s)")
            return pin

    elapsed = time.perf_counter() - start
    print(f"[-] Ingen träff bland {total} kombinationer ({elapsed:.2f} s).")
    return None


def main() -> int:
    if len(sys.argv) < 2 or len(sys.argv) > 3:
        print(f"Användning: {sys.argv[0]} <sha1-hex-hash> [pin-längd]")
        return 1

    target_hash = sys.argv[1].strip().lower()
    if not re.fullmatch(r"[0-9a-f]{40}", target_hash):
        print("FEL: Målhashen måste vara en giltig 40-teckens hexsträng (SHA-1).")
        return 1

    if len(sys.argv) == 3:
        try:
            length = int(sys.argv[2])
        except ValueError:
            print("FEL: pin-längd måste vara ett heltal.")
            return 1
        if length < 1:
            print("FEL: pin-längd måste vara minst 1.")
            return 1
    else:
        length = 6

    print(f"[*] Söker {length}-siffrig PIN ({10 ** length} kombinationer)...")
    print("[*] Algoritm: SHA-1(MD5(pin).digest())")
    print(f"[*] Målhash : {target_hash}")

    found = crack_pin(target_hash, length)
    return 0 if found is not None else 1


if __name__ == "__main__":
    raise SystemExit(main())
