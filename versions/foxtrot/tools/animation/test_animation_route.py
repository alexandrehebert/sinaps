import json
import math
import unittest

from animation_route import plan_route


PITCH = 64
LENGTH = 312
ORIGIN = complex(27, 35)
CARDINALS = [("east", 1), ("south", 1j), ("west", -1), ("north", -1j)]


def route(*directions, lengths=None, radius=22, lookahead=24):
    if lengths is None:
        lengths = [7] + [3] * (len(directions) - 1)
    points = [ORIGIN]
    for direction, count in zip(directions, lengths):
        points.append(points[-1] + direction * PITCH * count)
    return {"waypoints": [[point.real, point.imag] for point in points],
            "radius": radius, "lookahead": lookahead}


class RoutePlanningTests(unittest.TestCase):
    def test_all_eight_directed_quarter_turns(self):
        for index, (entry, incoming) in enumerate(CARDINALS):
            for sense in (-1, 1):
                exit, outgoing = CARDINALS[(index + sense) % len(CARDINALS)]
                with self.subTest(entry=entry, exit=exit):
                    plan = plan_route(route(incoming, outgoing), PITCH, LENGTH)
                    poses = plan["poses"]
                    self.assertEqual([pose["pose"] for pose in poses], list(range(1, 13)))
                    self.assertEqual({pose["turn"] for pose in poses}, {f"{entry}-to-{exit}"})
                    self.assertAlmostEqual(poses[-1]["gaze_degrees"] - poses[0]["gaze_degrees"], sense * 90)
                    self.assertTrue(any(pose["travel_degrees"] == poses[0]["travel_degrees"]
                                        for pose in poses[1:11]))
                    for before, after in zip(poses, poses[1:]):
                        self.assertGreater(after["station"], before["station"])
                        self.assertAlmostEqual(after["gaze_degrees"] - before["gaze_degrees"], sense * 90 / 11)
                    for pose in poses:
                        self.assertGreaterEqual(sense * (pose["gaze_degrees"] - pose["travel_degrees"]), -1e-9)
                        self.assertEqual(len(pose["cells"]), 5)
                        self.assertEqual(pose["socket"], pose["body_path"][-1])
                        for left, right in zip(pose["cells"], pose["cells"][1:]):
                            self.assertEqual(math.dist(left, right), PITCH)
                        body = pose["body_path"]
                        length = sum(math.dist(left, right) for left, right in zip(body, body[1:]))
                        self.assertAlmostEqual(length, LENGTH, delta=0.2)
                    self.assertEqual(plan, json.loads(json.dumps(plan)))

    def test_shared_endpoint_when_turn_sense_reverses(self):
        for directions in ((1, 1j, 1), (1j, 1, 1j), (-1j, 1, -1j), (1, -1j, 1)):
            with self.subTest(directions=directions):
                self.assert_shared_endpoint(directions)

    def test_shared_endpoint_for_touching_arcs(self):
        self.assert_shared_endpoint((1, 1j, 1), lengths=[7, 1, 3], radius=PITCH / 2)

    def test_shared_endpoint_when_both_turns_have_same_sense(self):
        self.assert_shared_endpoint((1, 1j, -1))

    def test_exported_sections_preserve_geometry_across_angle_seam(self):
        radius = 22
        plan = plan_route(route(-1j, 1, -1j, radius=radius), PITCH, LENGTH)
        first_line, first_bend, second_line, second_bend, final_line = plan["sections"]
        self.assertEqual([turn["entry_degrees"] for turn in plan["turns"]], [270, 360])
        self.assertEqual([turn["sweep_degrees"] for turn in plan["turns"]], [90, -90])
        self.assertEqual([first_line["incoming"], first_bend["outgoing"]], [[0, -1], [1, 0]])
        self.assertEqual([second_line["incoming"], second_bend["outgoing"]], [[1, 0], [0, -1]])
        self.assertEqual(final_line["incoming"], [0, -1])
        for current, following in zip(plan["sections"], plan["sections"][1:]):
            self.assertAlmostEqual(current["station"] + current["length"], following["station"])
            if current["outgoing"] == [0, 0]:
                displacement = [v * current["length"] for v in current["incoming"]]
            else:
                self.assertAlmostEqual(current["length"], radius * math.pi / 2)
                displacement = [radius * (entry + exit) for entry, exit in
                                zip(current["incoming"], current["outgoing"])]
            self.assertEqual([a + b for a, b in zip(current["origin"], displacement)], following["origin"])

    def assert_shared_endpoint(self, directions, **kwargs):
        plan = plan_route(route(*directions, **kwargs), PITCH, LENGTH)
        first_exit, second_entry = plan["poses"][11:13]
        for field in ("station", "socket", "travel_degrees", "gaze_degrees", "body_path", "cells"):
            self.assertEqual(first_exit[field], second_entry[field])
        self.assertGreater(first_exit["station"], plan["poses"][10]["station"])
        self.assertLess(second_entry["station"], plan["poses"][13]["station"])

    def test_rejects_geometry_that_leaves_the_grid_or_cannot_fit_the_body(self):
        diagonal = route(1, 1j)
        diagonal["waypoints"][1][1] += 1
        off_lattice = route(1, 1j)
        off_lattice["waypoints"][-1][1] += 1
        for invalid in (diagonal, off_lattice, route(1, -1), route(1, 1j, radius=40),
                        route(1, 1j, lengths=[3, 4])):
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                plan_route(invalid, PITCH, LENGTH)


if __name__ == "__main__":
    unittest.main()
