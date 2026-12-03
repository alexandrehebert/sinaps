"""Plan authoring keys on a rounded, orthogonal Foxtrot rail.

Waypoints are consecutive native-pixel cell centers, including a lead-in
and a runout. Interior waypoints turn through a signed quarter circle.
The first waypoint anchors the tile lattice. Positive angles turn clockwise
in screen coordinates. Logical cells remain on the original grid while the
body samples travel a fixed physical distance along the rounded rail.
"""

from bisect import bisect_left
from dataclasses import dataclass
from math import ceil, cos, floor, isclose, isfinite, pi, sin


DIRECTIONS = {1: "east", 1j: "south", -1: "west", -1j: "north"}
ANGLES = {1: 0, 1j: 90, -1: 180, -1j: 270}
POSE_COUNT = 12
BODY_CELL_COUNT = 5


def coordinates(point):
    return [point.real, point.imag]


@dataclass(frozen=True)
class Section:
    station: float
    length: float
    grid_station: float
    grid_length: float
    point: complex
    incoming: complex
    heading: float
    outgoing: complex = 0j

    @property
    def end(self):
        return self.station + self.length

    def sample(self, station):
        distance = min(self.length, max(0.0, station - self.station))
        if not self.outgoing:
            return self.point + self.incoming * distance, self.heading
        angle = distance / self.length * pi / 2
        radius = self.grid_length / 2
        point = self.point + radius * (self.incoming * sin(angle) + self.outgoing * (1 - cos(angle)))
        sense = (self.outgoing / self.incoming).imag
        return point, self.heading + sense * 90 * distance / self.length


def _grid_legs(waypoints, pitch):
    if len(waypoints) < 3:
        raise ValueError("route needs a lead-in, a corner and a runout")
    points = [complex(*point) for point in waypoints]
    if any(not (isfinite(p.real) and isfinite(p.imag)) for p in points):
        raise ValueError("route waypoints must be finite pixel coordinates")
    legs = []
    centers = [points[0]]
    for start, end in zip(points, points[1:]):
        delta = end - start
        if not delta or (delta.real and delta.imag):
            raise ValueError("route legs must be nonzero and orthogonal")
        direction = delta / abs(delta)
        tiles = round(abs(delta) / pitch)
        if tiles < 1 or not isclose(abs(delta), tiles * pitch, rel_tol=0, abs_tol=1e-6):
            raise ValueError("route waypoints must share the tile lattice")
        legs.append(direction)
        centers.extend(start + direction * pitch * cell for cell in range(1, tiles + 1))
    if any((right / left).real != 0 for left, right in zip(legs, legs[1:])):
        raise ValueError("each interior waypoint must turn exactly 90 degrees")
    return points, legs, centers


def _rail(points, legs, radius):
    sections = []
    arcs = []
    heading = ANGLES[legs[0]]
    station = 0.0
    grid_station = 0.0
    start = points[0]
    for leg, (direction, waypoint) in enumerate(zip(legs, points[1:])):
        at_corner = leg < len(legs) - 1
        end = waypoint - direction * radius if at_corner else waypoint
        straight_length = abs(end - start)
        if straight_length > 0:
            sections.append(Section(station, straight_length, grid_station, straight_length,
                                    start, direction, heading))
            station += straight_length
            grid_station += straight_length
        if at_corner:
            outgoing = legs[leg + 1]
            arc = Section(station, pi * radius / 2, grid_station, 2 * radius,
                          end, direction, heading, outgoing)
            arcs.append(arc)
            sections.append(arc)
            start = waypoint + outgoing * radius
            station = arc.end
            grid_station += arc.grid_length
            heading += (outgoing / direction).imag * 90
    return sections, arcs


def _gaze_in_turn(arc, station, lookahead):
    # Sample only this bend's tangent. A future corner in the opposite
    # direction must not cancel the current corner's lead near the handoff.
    def local_yaw(distance):
        return 90 * min(1.0, max(0.0, (distance - arc.station) / arc.length))

    travel = local_yaw(station)
    lead = sum(local_yaw(station + lookahead * step / 6) * (7 - step)
               for step in range(1, 7)) / 21 - travel
    if lead > 20:
        fraction = min((lead - 20) / 8, 1)
        lead = 20 + 4 * fraction * (2 - fraction)
    return travel + lead


def _station_at_gaze(arc, lookahead, gaze):
    lower = arc.station - lookahead
    upper = arc.end
    for _ in range(40):
        middle = (lower + upper) / 2
        if _gaze_in_turn(arc, middle, lookahead) < gaze:
            lower = middle
        else:
            upper = middle
    return upper


def plan_route(route, tile_pitch, body_length):
    """Return all guide poses in panel pixels, ordered by corner then key.

    Consecutive corners share a station at the middle of their intervening
    straight. The outgoing key and incoming key share geometry and angle
    at that station, including when the next corner changes turn sense.
    ``cells`` lists the five logical cell centers from tail to head.
    """
    radius = route["radius"]
    lookahead = route["lookahead"]
    if not all(isfinite(value) and value > 0 for value in (tile_pitch, body_length, radius, lookahead)):
        raise ValueError("tile pitch, body length, radius and lookahead must be positive and finite")
    if radius > tile_pitch / 2:
        raise ValueError("turn radius must fit within its corner tile")
    points, legs, cell_centers = _grid_legs(route["waypoints"], tile_pitch)
    sections, arcs = _rail(points, legs, radius)
    ends = [section.end for section in sections]

    def section_at(station):
        return sections[min(bisect_left(ends, station), len(sections) - 1)]

    def rail_point(station):
        return coordinates(section_at(station).sample(station)[0])

    def body_cells(station):
        section = section_at(station)
        fraction = (station - section.station) / section.length
        logical_station = section.grid_station + fraction * section.grid_length
        cell = floor(logical_station / tile_pitch + 0.5)
        if cell < BODY_CELL_COUNT - 1:
            raise ValueError("route lead-in must fit five logical body cells")
        return [coordinates(center) for center in cell_centers[cell - BODY_CELL_COUNT + 1:cell + 1]]

    first_station = arcs[0].station - lookahead
    if first_station < body_length:
        raise ValueError("route lead-in must fit the body before gaze anticipation begins")
    handoffs = [(first.end + second.station) / 2 for first, second in zip(arcs, arcs[1:])]
    boundaries = [first_station, *handoffs, arcs[-1].end]
    samples = max(1, ceil(16 * body_length / tile_pitch))
    poses = []
    turns = []
    for index, arc in enumerate(arcs):
        name = f"{DIRECTIONS[arc.incoming]}-to-{DIRECTIONS[arc.outgoing]}"
        sense = int((arc.outgoing / arc.incoming).imag)
        start, end = boundaries[index:index + 2]
        effective_lookahead = min(lookahead, max(0, arc.station - start))
        turns.append({"turn": name, "corner": index + 1, "sense": sense, "start_station": start,
                      "end_station": end, "bend_entry_station": arc.station,
                      "bend_exit_station": arc.end, "lookahead": effective_lookahead,
                      "entry_degrees": arc.heading, "sweep_degrees": sense * 90})
        for key in range(POSE_COUNT):
            gaze = 90 * key / (POSE_COUNT - 1)
            if key == 0:
                station = start
            elif key == POSE_COUNT - 1:
                station = end
            else:
                station = _station_at_gaze(arc, effective_lookahead, gaze)
            socket, travel = section_at(station).sample(station)
            poses.append({
                "turn": name, "corner": index + 1, "pose": key + 1, "station": station,
                "socket": coordinates(socket), "travel_degrees": travel,
                "gaze_degrees": arc.heading + sense * gaze, "cells": body_cells(station),
                "body_path": [rail_point(station - body_length * (1 - step / samples))
                              for step in range(samples + 1)],
            })

    route_samples = ceil(ends[-1] / (tile_pitch / 16))
    return {"grid_origin": coordinates(points[0]), "tile_pitch": tile_pitch, "body_length": body_length,
            "turns": turns, "poses": poses,
            "sections": [{"station": section.station, "length": section.length,
                          "origin": coordinates(section.point), "incoming": coordinates(section.incoming),
                          "outgoing": coordinates(section.outgoing), "heading_degrees": section.heading}
                         for section in sections],
            "rail_path": [rail_point(ends[-1] * step / route_samples) for step in range(route_samples + 1)]}
