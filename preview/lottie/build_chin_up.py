"""Build a strict pronated chin-up Lottie. Preview only, not used by the app."""

import json
import math
from pathlib import Path

FPS = 60
# Hang, pull, hold with the chin over the bar, lower, hang. 120 frames at
# 60 fps is a 2 second loop, twice as fast as the first preview.
FRAMES = 120
WIDTH = 480
HEIGHT = 720

AMBER = [0.961, 0.620, 0.043, 1]

CX = 240
BAR_Y = 118
HAND_Y = 124
HAND_L = (156, HAND_Y)
HAND_R = (324, HAND_Y)
HEAD_R = 24


def smooth(u: float) -> float:
    u = min(1.0, max(0.0, u))
    return u * u * (3 - 2 * u)


def lift_at(frame: int) -> float:
    if frame < 12:
        return 0.0
    if frame < 52:
        return smooth((frame - 12) / 40)
    if frame < 72:
        return 1.0
    if frame < 112:
        return 1 - smooth((frame - 72) / 40)
    return 0.0


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def flared_elbow(hand, shoulder, bend: float, side: float):
    """Elbow stays on a straight arm when bend is 0, then moves outward."""
    sx, sy = shoulder
    hx, hy = hand
    dx, dy = hx - sx, hy - sy
    dist = math.hypot(dx, dy) or 1.0
    ux, uy = dx / dist, dy / dist
    px = sx + ux * min(78.0, dist * 0.5)
    py = sy + uy * min(78.0, dist * 0.5)
    ox, oy = -uy, ux
    if side < 0 and ox > 0 or side > 0 and ox < 0:
        ox, oy = -ox, -oy
    amount = bend * 62
    # Extra downward shift keeps the elbow below the shoulder, so the bend
    # reads as a pull instead of a shrug.
    return (px + ox * amount, py + oy * amount + bend * 46)


def pose(lift: float):
    # Shoulders rise under the hands. Elbows bend outward. Hips stay centered,
    # so the body does not swing.
    shoulder_y = lerp(308, 176, lift)
    shoulder_x = lerp(62, 90, lift)
    shoulder_l = (CX - shoulder_x, shoulder_y)
    shoulder_r = (CX + shoulder_x, shoulder_y)
    bend = smooth(lift)
    elbow_l = flared_elbow(HAND_L, shoulder_l, bend, -1)
    elbow_r = flared_elbow(HAND_R, shoulder_r, bend, 1)
    head = (CX, shoulder_y - lerp(64, 104, lift))
    hip_y = shoulder_y + 128
    hip = (CX, hip_y)
    knee_l = (CX - 18, hip_y + 108)
    knee_r = (CX + 18, hip_y + 108)
    foot_l = (CX - 16, hip_y + 210)
    foot_r = (CX + 16, hip_y + 210)
    waist = 34
    return {
        "head": head,
        "shoulder_l": shoulder_l,
        "shoulder_r": shoulder_r,
        "elbow_l": elbow_l,
        "elbow_r": elbow_r,
        "hip": hip,
        "waist_l": (CX - waist, hip_y),
        "waist_r": (CX + waist, hip_y),
        "knee_l": knee_l,
        "knee_r": knee_r,
        "foot_l": foot_l,
        "foot_r": foot_r,
    }


def transform():
    return {
        "ty": "tr",
        "p": {"a": 0, "k": [0, 0]},
        "a": {"a": 0, "k": [0, 0]},
        "s": {"a": 0, "k": [100, 100]},
        "r": {"a": 0, "k": 0},
        "o": {"a": 0, "k": 100},
        "sk": {"a": 0, "k": 0},
        "sa": {"a": 0, "k": 0},
    }


def path_keys(samples, closed=False):
    keys = []
    last = len(samples) - 1
    for frame, points in enumerate(samples):
        key = {
            "t": frame,
            "s": [
                {
                    "i": [[0, 0] for _ in points],
                    "o": [[0, 0] for _ in points],
                    "v": [[round(x, 1), round(y, 1)] for x, y in points],
                    "c": closed,
                }
            ],
        }
        if frame != last:
            key["i"] = {"x": 0.5, "y": 0.5}
            key["o"] = {"x": 0.5, "y": 0.5}
        keys.append(key)
    return keys


def point_keys(samples):
    keys = []
    last = len(samples) - 1
    for frame, (x, y) in enumerate(samples):
        key = {"t": frame, "s": [round(x, 1), round(y, 1)]}
        if frame != last:
            key["i"] = {"x": [0.5, 0.5], "y": [1, 1]}
            key["o"] = {"x": [0.5, 0.5], "y": [0, 0]}
        keys.append(key)
    return keys


def filled(name, samples, color):
    return {
        "ty": "gr",
        "nm": name,
        "it": [
            {"ty": "sh", "nm": "path", "ks": {"a": 1, "k": path_keys(samples, closed=True)}},
            {
                "ty": "fl",
                "nm": "fill",
                "c": {"a": 0, "k": color},
                "o": {"a": 0, "k": 100},
                "r": 1,
            },
            transform(),
        ],
    }


def stroke(name, samples, width, color):
    return {
        "ty": "gr",
        "nm": name,
        "it": [
            {"ty": "sh", "nm": "path", "ks": {"a": 1, "k": path_keys(samples)}},
            {
                "ty": "st",
                "nm": "stroke",
                "c": {"a": 0, "k": color},
                "o": {"a": 0, "k": 100},
                "w": {"a": 0, "k": width},
                "lc": 2,
                "lj": 2,
                "ml": 4,
            },
            transform(),
        ],
    }


def filled_ellipse(name, samples, size, color):
    return {
        "ty": "gr",
        "nm": name,
        "it": [
            {
                "ty": "el",
                "nm": "ellipse",
                "d": 1,
                "s": {"a": 0, "k": size},
                "p": {"a": 1, "k": point_keys(samples)},
            },
            {
                "ty": "fl",
                "nm": "fill",
                "c": {"a": 0, "k": color},
                "o": {"a": 0, "k": 100},
                "r": 1,
            },
            transform(),
        ],
    }


def static_round_rect(name, center, size, radius, color):
    return {
        "ty": "gr",
        "nm": name,
        "it": [
            {
                "ty": "rc",
                "nm": "rect",
                "d": 1,
                "s": {"a": 0, "k": size},
                "p": {"a": 0, "k": center},
                "r": {"a": 0, "k": radius},
            },
            {
                "ty": "fl",
                "nm": "fill",
                "c": {"a": 0, "k": color},
                "o": {"a": 0, "k": 100},
                "r": 1,
            },
            transform(),
        ],
    }


def main():
    frames = [pose(lift_at(frame)) for frame in range(FRAMES)]

    def series(key):
        return [frame[key] for frame in frames]

    neck = [
        [
            (frame["head"][0], frame["head"][1] + HEAD_R - 2),
            (
                (frame["shoulder_l"][0] + frame["shoulder_r"][0]) / 2,
                frame["shoulder_l"][1],
            ),
        ]
        for frame in frames
    ]
    torso = [
        [
            frame["shoulder_l"],
            frame["shoulder_r"],
            (frame["waist_r"][0], frame["waist_r"][1] + 48),
            (frame["waist_l"][0], frame["waist_l"][1] + 48),
        ]
        for frame in frames
    ]
    # Body first, then the bar so it hides the neck as the chin passes, then
    # the head and hands in front of the bar.
    shapes = [
        static_round_rect("post-left", [78, 78], [14, 96], 5, AMBER),
        static_round_rect("post-right", [402, 78], [14, 96], 5, AMBER),
        stroke(
            "shin-left",
            [[frame["knee_l"], frame["foot_l"]] for frame in frames],
            20,
            AMBER,
        ),
        stroke(
            "shin-right",
            [[frame["knee_r"], frame["foot_r"]] for frame in frames],
            20,
            AMBER,
        ),
        stroke(
            "thigh-left",
            [[frame["waist_l"], frame["knee_l"]] for frame in frames],
            30,
            AMBER,
        ),
        stroke(
            "thigh-right",
            [[frame["waist_r"], frame["knee_r"]] for frame in frames],
            30,
            AMBER,
        ),
        filled("torso", torso, AMBER),
        filled_ellipse("delt-left", series("shoulder_l"), [46, 42], AMBER),
        filled_ellipse("delt-right", series("shoulder_r"), [46, 42], AMBER),
        stroke(
            "arm-left",
            [[frame["shoulder_l"], frame["elbow_l"], HAND_L] for frame in frames],
            28,
            AMBER,
        ),
        stroke(
            "arm-right",
            [[frame["shoulder_r"], frame["elbow_r"], HAND_R] for frame in frames],
            28,
            AMBER,
        ),
        filled_ellipse("elbow-left", series("elbow_l"), [32, 32], AMBER),
        filled_ellipse("elbow-right", series("elbow_r"), [32, 32], AMBER),
        stroke("neck", neck, 18, AMBER),
        static_round_rect("bar", [CX, BAR_Y], [360, 16], 8, AMBER),
        filled_ellipse("hand-left", [HAND_L] * FRAMES, [26, 20], AMBER),
        filled_ellipse("hand-right", [HAND_R] * FRAMES, [26, 20], AMBER),
        filled_ellipse("head", series("head"), [HEAD_R * 2, HEAD_R * 2 + 4], AMBER),
    ]

    animation = {
        "v": "5.7.4",
        "fr": FPS,
        "ip": 0,
        "op": FRAMES,
        "w": WIDTH,
        "h": HEIGHT,
        "nm": "Chin-up prone strict",
        "ddd": 0,
        "assets": [],
        "layers": [
            {
                "ddd": 0,
                "ind": 1,
                "ty": 4,
                "nm": "athlete",
                "sr": 1,
                "ks": {
                    "o": {"a": 0, "k": 100},
                    "r": {"a": 0, "k": 0},
                    "p": {"a": 0, "k": [0, 0, 0]},
                    "a": {"a": 0, "k": [0, 0, 0]},
                    "s": {"a": 0, "k": [100, 100, 100]},
                },
                "ao": 0,
                "shapes": shapes,
                "ip": 0,
                "op": FRAMES,
                "st": 0,
                "bm": 0,
            }
        ],
    }
    out = Path(__file__).with_name("chin-up-prone-strict.json")
    out.write_text(json.dumps(animation, separators=(",", ":")))
    hang = frames[0]
    top = frames[60]
    print(f"wrote {out} ({out.stat().st_size} bytes)")
    print("hang head", hang["head"], "elbow", tuple(round(v, 1) for v in hang["elbow_l"]))
    print("top head", top["head"], "chin", round(top["head"][1] + HEAD_R, 1), "bar", BAR_Y)
    print("top elbow", tuple(round(v, 1) for v in top["elbow_l"]))


if __name__ == "__main__":
    main()
