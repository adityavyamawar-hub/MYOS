"""Check frame compatibility around the four LZ4 block sizes in a test VM."""

import random
import subprocess
import unittest

STOCK = "/usr/bin/lz4"
SELECTOR = "/usr/bin/myos-lz4"


def run(command, *options, data):
    return subprocess.run(
        [command, *options, "-c"], input=data, stdout=subprocess.PIPE,
        timeout=20, check=True
    ).stdout


class BlockTest(unittest.TestCase):
    def check_frame(self, data, flag, checksum):
        options = ["-1", "-T2", flag]
        if checksum:
            options.append("-BX")
        stock = run(STOCK, *options, data=data)
        selected = run(SELECTOR, *options, data=data)
        self.assertEqual(run(STOCK, "-d", data=selected), data)
        self.assertEqual(run(SELECTOR, "-d", data=stock), data)
        self.assertEqual(selected, stock)

    def test_block_edges(self):
        rng = random.Random(42)
        for block_id, size in enumerate((65536, 262144, 1048576, 4194304), start=4):
            flag = f"-B{block_id}"
            raw = rng.randbytes(size + 1)
            for delta in (-1, 0, 1):
                n = size + delta
                cases = {
                    "random": raw[:n],
                    "zeros": bytes(n),
                    "mixed": raw[:n // 2] + bytes(n - n // 2),
                }
                for case, data in cases.items():
                    for checksum in (False, True):
                        with self.subTest(block=size, n=n, case=case, checksum=checksum):
                            self.check_frame(data, flag, checksum)
            # Close to the break-even point for storing a raw block.
            for delta in (-8, -4, -1, 0, 1, 4, 8):
                zeros = size // 255 + delta
                with self.subTest(block=size, zeros=zeros):
                    self.check_frame(raw[:size - zeros] + bytes(zeros), flag, False)


if __name__ == "__main__":
    unittest.main(verbosity=2)
