
#!/usr/bin/env python3

from pathlib import Path
import subprocess
import sys

# =====================================
# Paths
# =====================================

ROOT = Path(__file__).resolve().parent

BIN_DIR = ROOT.parent / "riscv-tests" / "build"

HEX_FILE = ROOT / "build" / "simple.hex"

SIMULATOR = ROOT / "build" / "cpu_system_obj" / "Vtb_cpu_system"

# =====================================
# Convert BIN to HEX
# Little Endian
# =====================================

def bin_to_hex(bin_file, hex_file):

    data = bin_file.read_bytes()

    with hex_file.open("w") as f:

        for i in range(0, len(data), 4):

            word = data[i:i + 4]

            word = word.ljust(4, b"\x00")

            value = int.from_bytes(word, "little")

            f.write(f"{value:08x}\n")
    
    data_hex_file = ROOT / "build" / "simple_data.hex"

    with data_hex_file.open("w") as f:

        for byte in data:
            f.write(f"{byte:02x}\n")


    return len(data)


# =====================================
# Run One Test
# =====================================

def run_test(bin_file):

    name = bin_file.name.replace("-riscv32-npc.bin", "")

    size = bin_to_hex(bin_file, HEX_FILE)

    print(f"\n{'=' * 55}")
    print(f"TEST: {name}")
    print(f"BIN SIZE: {size} bytes")
    print(f"{'=' * 55}")

    try:

        result = subprocess.run(
            [str(SIMULATOR)],
            cwd=ROOT,
            capture_output=True,
            text=True,
            timeout=60
        )

        output = result.stdout + result.stderr

        if "SYSTEM TEST PASS" in output and result.returncode == 0:

            print(f"[PASS] {name}")
            return True

        else:

            print(f"[FAIL] {name}")
            print(f"Return code: {result.returncode}")

            print("\nSimulation output:")
            print(output[-6000:])

            return False

    except subprocess.TimeoutExpired:

        print(f"[TIMEOUT] {name}")
        return False


# =====================================
# Main
# =====================================

def main():

    tests = sorted(
        BIN_DIR.glob("*-riscv32-npc.bin")
    )

    if not tests:

        print("ERROR: No BIN files found!")
        sys.exit(1)

    if not SIMULATOR.exists():

        print("ERROR: Verilator simulator not found!")
        print("Please run: make build-cpu-system")
        sys.exit(1)

    print("=" * 55)
    print("       RV32I OFFICIAL TEST SUITE")
    print("=" * 55)

    print(f"Total tests: {len(tests)}")

    passed = []
    failed = []

    for test in tests:

        if run_test(test):
            passed.append(test.name)
        else:
            failed.append(test.name)

    # =================================
    # Summary
    # =================================

    print("\n")
    print("=" * 55)
    print("             TEST SUMMARY")
    print("=" * 55)

    print(f"TOTAL : {len(tests)}")
    print(f"PASS  : {len(passed)}")
    print(f"FAIL  : {len(failed)}")

    print("\nPassed tests:")

    for name in passed:
        print(f"  [PASS] {name}")

    if failed:

        print("\nFailed tests:")

        for name in failed:
            print(f"  [FAIL] {name}")

    print("\n" + "=" * 55)

    if failed:
        print("RV32I TEST SUITE FAILED")
        sys.exit(1)

    print("ALL RV32I TESTS PASSED!")
    sys.exit(0)


if __name__ == "__main__":
    main()

