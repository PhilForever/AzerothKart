#!/usr/bin/env python3
"""BLP2 pictures with DXT1 (BC1) colour, written and read back without any
tool but numpy: the release package's compressed track pictures
(scripts/build_release.py).

The game client reads two picture formats from an addon: TGA (what the
source tree holds, uncompressed) and its own BLP. A BLP2 with DXT1 colour
is eight times smaller than a 32-bit TGA and is what the client's own art
and most large addons use. DXT1 is lossy: each 4 x 4 block of pixels keeps
two 16-bit colours and may use them and the two mixes between them. This
encoder spends its effort where that hurts least:

- the two colours start on the block's main colour axis and are refined by
  least squares against the pixels that chose each of the four colours;
- they are then nudged a step at a time in their own 5-6-5 bit space while
  the decoded block gets closer to the original, which a least-squares
  answer rounded to 16 bits does not find;
- a block of one colour takes the pair whose mix is nearest to it.

Only opaque pictures are handled (DXT1 without its one-bit transparency):
`encode_bc1` refuses nothing, but the packager only gives it pictures whose
alpha is 255 everywhere. Decoding (`decode_bc1`, `read_blp2`) exists so the
packager can prove what it wrote.
"""
from __future__ import annotations

import struct
from pathlib import Path

import numpy as np

BLP2_HEADER = 148 + 1024           # fixed header and the unused 256-colour palette
CHUNK = 1 << 15                    # blocks worked on at once (bounds memory)
MIX = np.array([1.0, 0.0, 2.0 / 3.0, 1.0 / 3.0], dtype=np.float32)   # share of colour 0 in indices 0..3


# -- TGA ---------------------------------------------------------------------

def read_tga(path) -> np.ndarray:
    """An uncompressed 24- or 32-bit true-colour TGA as RGBA uint8, top row first."""
    data = Path(path).read_bytes()
    id_length, colour_map, kind = data[0], data[1], data[2]
    width, height, depth, descriptor = struct.unpack_from("<HHBB", data, 12)
    if colour_map != 0 or kind != 2 or depth not in (24, 32):
        raise ValueError(f"{path}: only uncompressed 24/32-bit true-colour TGA is handled")
    channels = depth // 8
    pixels = np.frombuffer(data, dtype=np.uint8, count=width * height * channels,
                           offset=18 + id_length).reshape(height, width, channels)
    if not descriptor & 0x20:      # bottom-left origin: the first row stored is the bottom one
        pixels = pixels[::-1]
    if descriptor & 0x10:
        pixels = pixels[:, ::-1]
    rgba = np.empty((height, width, 4), dtype=np.uint8)
    rgba[..., 0], rgba[..., 1], rgba[..., 2] = pixels[..., 2], pixels[..., 1], pixels[..., 0]
    rgba[..., 3] = pixels[..., 3] if channels == 4 else 255
    return rgba


# -- DXT1 --------------------------------------------------------------------

def _expand(q: np.ndarray) -> np.ndarray:
    """5-6-5 bit colours (..., 3) as the 8-bit colours a decoder makes of them."""
    r, g, b = q[..., 0], q[..., 1], q[..., 2]
    return np.stack(((r << 3) | (r >> 2), (g << 2) | (g >> 4), (b << 3) | (b >> 2)), axis=-1)


def _quantise(colour: np.ndarray) -> np.ndarray:
    scale = np.array([31.0 / 255.0, 63.0 / 255.0, 31.0 / 255.0], dtype=np.float32)
    top = np.array([31, 63, 31], dtype=np.int32)
    return np.clip(np.rint(colour * scale), 0, top).astype(np.int32)


def _palette(q0: np.ndarray, q1: np.ndarray) -> np.ndarray:
    """The four colours of each block (N, 4, 3) as a decoder computes them."""
    c0, c1 = _expand(q0).astype(np.int32), _expand(q1).astype(np.int32)
    return np.stack((c0, c1, (2 * c0 + c1 + 1) // 3, (c0 + 2 * c1 + 1) // 3), axis=1).astype(np.float32)


def _assign(pixels: np.ndarray, q0: np.ndarray, q1: np.ndarray):
    """Each pixel's nearest of the four colours, and each block's squared error."""
    palette = _palette(q0, q1)
    distance = ((pixels[:, :, None, :] - palette[:, None, :, :]) ** 2).sum(axis=3)
    index = distance.argmin(axis=2)
    return index, np.take_along_axis(distance, index[..., None], axis=2)[..., 0].sum(axis=1)


def _single_colour_tables():
    """For every 8-bit value, the 5-bit and 6-bit pairs whose two-thirds mix is
    nearest to it: a block of one colour then lands within a step or two of
    it instead of on the nearest of 32 or 64 levels."""
    tables = []
    for bits in (5, 6):
        levels = np.arange(1 << bits)
        full = (levels << (8 - bits)) | (levels >> (2 * bits - 8))
        mix = (2 * full[:, None] + full[None, :] + 1) // 3
        error = np.abs(mix[None, :, :] - np.arange(256)[:, None, None])
        # A wide pair is decoded less exactly by some hardware: prefer the
        # narrowest pair among the nearest.
        spread = np.abs(full[:, None] - full[None, :])[None, :, :]
        best = (error * 1024 + spread).reshape(256, -1).argmin(axis=1)
        tables.append(np.stack(np.unravel_index(best, mix.shape), axis=1).astype(np.int32))
    return tables


_SINGLE5, _SINGLE6 = _single_colour_tables()


def _encode_chunk(pixels: np.ndarray, passes: int) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """pixels: float32 (N, 16, 3) -> the two 5-6-5 colours and the indices."""
    count = pixels.shape[0]
    mean = pixels.mean(axis=1)
    centred = pixels - mean[:, None, :]
    # The main axis of each block's colours, by a few power iterations on its
    # covariance, started along the box the colours span.
    covariance = np.einsum("nik,nil->nkl", centred, centred)
    axis = pixels.max(axis=1) - pixels.min(axis=1) + 1e-3
    for _ in range(8):
        axis = np.einsum("nkl,nl->nk", covariance, axis)
        axis /= np.linalg.norm(axis, axis=1, keepdims=True) + 1e-12
    along = np.einsum("nik,nk->ni", centred, axis)
    starts = [(mean + axis * along.max(axis=1, keepdims=True), mean + axis * along.min(axis=1, keepdims=True))]
    # A second start: the two pixels of the block that are furthest apart
    # (blocks of three or more unlike colours do not lie along one axis).
    apart = ((pixels[:, :, None, :] - pixels[:, None, :, :]) ** 2).sum(axis=3).reshape(count, 256).argmax(axis=1)
    rows_all = np.arange(count)
    starts.append((pixels[rows_all, apart // 16], pixels[rows_all, apart % 16]))

    best_error = np.full(count, np.inf, dtype=np.float32)
    best_q0 = np.zeros((count, 3), dtype=np.int32)
    best_q1 = np.zeros((count, 3), dtype=np.int32)
    best_index = np.zeros((count, 16), dtype=np.int64)

    def keep(q0, q1, index, error, rows=None):
        nonlocal best_error
        better = error < (best_error if rows is None else best_error[rows])
        where = np.flatnonzero(better) if rows is None else rows[better]
        best_error[where] = error[better]
        best_q0[where], best_q1[where], best_index[where] = q0[better], q1[better], index[better]

    # From each start: assign, then solve for the two colours that suit that
    # assignment best, a few times over.
    for e0, e1 in starts:
        for _ in range(4):
            q0, q1 = _quantise(e0), _quantise(e1)
            index, error = _assign(pixels, q0, q1)
            keep(q0, q1, index, error)
            a = MIX[index]
            b = 1.0 - a
            aa, ab, bb = (a * a).sum(axis=1), (a * b).sum(axis=1), (b * b).sum(axis=1)
            x = np.einsum("ni,nik->nk", a, pixels)
            y = np.einsum("ni,nik->nk", b, pixels)
            det = aa * bb - ab * ab
            solvable = det > 1e-4
            safe = np.where(solvable, det, 1.0)[:, None]
            e0 = np.where(solvable[:, None], np.clip((bb[:, None] * x - ab[:, None] * y) / safe, 0, 255), e0)
            e1 = np.where(solvable[:, None], np.clip((aa[:, None] * y - ab[:, None] * x) / safe, 0, 255), e1)

    # A block of exactly one colour: the pair whose mix is nearest to it.
    flat = np.flatnonzero((pixels.max(axis=1) == pixels.min(axis=1)).all(axis=1))
    if flat.size:
        colour = pixels[flat, 0, :].astype(np.int32)
        pairs = (_SINGLE5[colour[:, 0]], _SINGLE6[colour[:, 1]], _SINGLE5[colour[:, 2]])
        q0 = np.stack([pair[:, 0] for pair in pairs], axis=1)
        q1 = np.stack([pair[:, 1] for pair in pairs], axis=1)
        index, error = _assign(pixels[flat], q0, q1)
        keep(q0, q1, index, error, flat)

    # Nudge each 5-6-5 component a step either way while the block improves.
    top = np.array([31, 63, 31], dtype=np.int32)
    for _ in range(passes):
        rows = np.flatnonzero(best_error > 0.5)
        if not rows.size:
            break
        block = pixels[rows]
        improved = False
        for endpoint in (0, 1):
            for channel in range(3):
                for step in (-1, 1):
                    q0, q1 = best_q0[rows].copy(), best_q1[rows].copy()
                    moved = (q0 if endpoint == 0 else q1)
                    moved[:, channel] = np.clip(moved[:, channel] + step, 0, top[channel])
                    index, error = _assign(block, q0, q1)
                    if (error < best_error[rows]).any():
                        improved = True
                    keep(q0, q1, index, error, rows)
        if not improved:
            break
    return best_q0, best_q1, best_index


def encode_bc1(rgb: np.ndarray, passes: int = 3) -> bytes:
    """An opaque picture (H, W, 3) uint8, both sides multiples of four, as DXT1
    blocks in reading order. Every block uses the four-colour form."""
    height, width = rgb.shape[:2]
    if height % 4 or width % 4 or rgb.shape[2] != 3:
        raise ValueError("DXT1 needs RGB with both sides multiples of four")
    blocks = rgb.reshape(height // 4, 4, width // 4, 4, 3).transpose(0, 2, 1, 3, 4).reshape(-1, 16, 3)
    out = np.empty((blocks.shape[0], 8), dtype=np.uint8)
    for start in range(0, blocks.shape[0], CHUNK):
        q0, q1, index = _encode_chunk(blocks[start:start + CHUNK].astype(np.float32), passes)
        c0 = (q0[:, 0] << 11) | (q0[:, 1] << 5) | q0[:, 2]
        c1 = (q1[:, 0] << 11) | (q1[:, 1] << 5) | q1[:, 2]
        # The four-colour form needs colour 0 the larger number: swap the pair
        # (and each pixel's choice with it) where it is the smaller.
        swap = c0 < c1
        c0, c1 = np.where(swap, c1, c0), np.where(swap, c0, c1)
        index = np.where(swap[:, None], index ^ 1, index)
        # Equal colours select the three-colour form, whose fourth index is
        # transparent black: such a block uses index 0 only.
        index = np.where((c0 == c1)[:, None], 0, index)
        bits = (index.astype(np.uint32) << (2 * np.arange(16, dtype=np.uint32))).sum(axis=1, dtype=np.uint32)
        part = out[start:start + CHUNK]
        part[:, 0], part[:, 1] = c0 & 0xFF, c0 >> 8
        part[:, 2], part[:, 3] = c1 & 0xFF, c1 >> 8
        for byte in range(4):
            part[:, 4 + byte] = (bits >> (8 * byte)) & 0xFF
    return out.tobytes()


def decode_bc1(data: bytes, width: int, height: int) -> np.ndarray:
    """DXT1 blocks as RGB uint8 (H, W, 3), by the usual integer rules. A block in
    the three-colour form decodes its fourth index as black; `encode_bc1`
    never writes one."""
    blocks = np.frombuffer(data, dtype=np.uint8, count=(width // 4) * (height // 4) * 8).reshape(-1, 8).astype(np.int32)
    c0 = blocks[:, 0] | (blocks[:, 1] << 8)
    c1 = blocks[:, 2] | (blocks[:, 3] << 8)

    def colour(c):
        return _expand(np.stack(((c >> 11) & 31, (c >> 5) & 63, c & 31), axis=1))

    p0, p1 = colour(c0), colour(c1)
    four = (c0 > c1)[:, None]
    palette = np.stack((p0, p1, np.where(four, (2 * p0 + p1 + 1) // 3, (p0 + p1) // 2),
                        np.where(four, (p0 + 2 * p1 + 1) // 3, 0)), axis=1)
    bits = (blocks[:, 4] | (blocks[:, 5] << 8) | (blocks[:, 6] << 16) | (blocks[:, 7] << 24)).astype(np.uint32)
    index = (bits[:, None] >> (2 * np.arange(16, dtype=np.uint32))) & 3
    pixels = np.take_along_axis(palette, index[:, :, None].astype(np.int64), axis=1)
    return pixels.reshape(height // 4, width // 4, 4, 4, 3).transpose(0, 2, 1, 3, 4).reshape(height, width, 3).astype(np.uint8)


def uses_three_colour_form(data: bytes) -> bool:
    blocks = np.frombuffer(data, dtype=np.uint8).reshape(-1, 8).astype(np.int32)
    c0 = blocks[:, 0] | (blocks[:, 1] << 8)
    c1 = blocks[:, 2] | (blocks[:, 3] << 8)
    bits = (blocks[:, 4] | (blocks[:, 5] << 8) | (blocks[:, 6] << 16) | (blocks[:, 7] << 24)).astype(np.uint32)
    index = (bits[:, None] >> (2 * np.arange(16, dtype=np.uint32))) & 3
    return bool(((c0 <= c1)[:, None] & (index == 3)).any())


# -- BLP2 --------------------------------------------------------------------

def write_blp2_dxt1(path, width: int, height: int, blocks: bytes) -> None:
    """One opaque DXT1 picture, without smaller copies (mipmaps): the client
    then samples it as it samples a TGA, which has none either."""
    if len(blocks) != (width // 4) * (height // 4) * 8:
        raise ValueError("block data does not match the picture's size")
    for side in (width, height):
        if side < 4 or side & (side - 1):
            raise ValueError("the client's pictures have power-of-two sides")
    header = struct.pack("<4sIBBBBII", b"BLP2", 1,      # type 1: not JPEG
                         2,                              # compression 2: DXT
                         0,                              # alpha depth 0: opaque
                         0,                              # alpha type 0: DXT1
                         0,                              # no mipmaps
                         width, height)
    offsets = [BLP2_HEADER] + [0] * 15
    sizes = [len(blocks)] + [0] * 15
    header += struct.pack("<16I", *offsets) + struct.pack("<16I", *sizes) + bytes(1024)
    assert len(header) == BLP2_HEADER
    Path(path).write_bytes(header + blocks)


def read_blp2(path) -> dict:
    """The header fields of a BLP2 file and its first picture's bytes."""
    data = Path(path).read_bytes()
    magic, kind, compression, alpha_depth, alpha_type, mips, width, height = struct.unpack_from("<4sIBBBBII", data, 0)
    if magic != b"BLP2":
        raise ValueError(f"{path}: not a BLP2 file")
    offsets = struct.unpack_from("<16I", data, 20)
    sizes = struct.unpack_from("<16I", data, 84)
    return {"type": kind, "compression": compression, "alpha_depth": alpha_depth, "alpha_type": alpha_type,
            "mipmaps": mips, "width": width, "height": height, "offsets": offsets, "sizes": sizes,
            "length": len(data), "data": data[offsets[0]:offsets[0] + sizes[0]]}


def psnr(original: np.ndarray, decoded: np.ndarray) -> float:
    error = ((original.astype(np.float64) - decoded.astype(np.float64)) ** 2).mean()
    return float("inf") if error == 0 else float(10 * np.log10(255.0 ** 2 / error))
