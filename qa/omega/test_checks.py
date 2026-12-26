"""Synthetic input only. These tests contain no physical benchmark results."""
from copy import deepcopy
import unittest

from physical import review, STAGES
from verify import route


class CheckTests(unittest.TestCase):
    def setUp(self):
        stages = [dict(stage=name, frames=1800, seconds=60, avg_fps=30, low_1=24, p95_ms=41.7, p99_ms=50)
                  for name in STAGES]
        case = dict(cpu="demo", gpu="Intel UHD synthetic", engine="4.8", platform="Linux", display="X11",
                    quality=0, short=False, renderer="gl_compatibility", resolution="(1280, 720)",
                    scale_3d=0.6, stages=stages)
        self.runs = [deepcopy(case) for _ in range(4)]

    def test_limit_and_warmup(self):
        self.runs[0]["stages"][0]["low_1"] = 1
        self.assertTrue(review(self.runs)[0])
        for run in self.runs[1:3]:
            run["stages"][0]["low_1"] = 23.99
        self.assertFalse(review(self.runs)[0])

    def test_invalid_inputs(self):
        for key, value in (("gpu", "llvmpipe"), ("short", True), ("display", "headless"), ("scale_3d", 0.5)):
            with self.subTest(key=key), self.assertRaises(ValueError):
                review([dict(run, **{key: value}) for run in self.runs])
        self.runs[2]["stages"][1]["p95_ms"] = float("nan")
        with self.assertRaises(ValueError):
            review(self.runs)

    def test_routes(self):
        log = "START 1 to 2 at origin\nCOMPLETE 1 t 2.0\nCOMPLETE 2 t 4.1\n"
        self.assertEqual(route(log, 2), 4.1)
        for bad in (log[:-7], "FIXTURE 1\n" + log, log.replace("2 t", "1 t"), log.replace("4.1", "1.2")):
            with self.assertRaises(ValueError):
                route(bad, 2)


if __name__ == "__main__":
    unittest.main()
