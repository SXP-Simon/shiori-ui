"""Prepare both Shiori Text faces from the pinned LXGW WenKai Lite release."""

import argparse
import hashlib
import re
from collections import Counter, deque
from dataclasses import dataclass
from io import BytesIO
from math import isqrt
from pathlib import Path

from fontTools.ttLib import TTFont

# Original files from lxgw/LxgwWenKai-Lite v1.530, under fonts/TTF.
SOURCE_SHA256 = {
    "Regular": "f799a538a3355877e597a0ae04050e897932c9ae7689eb9227c2953c5dd549ea",
    "Medium": "9282063131640c9558a102560cf6d6f8ecc4bb441e74f2bcff032ce4786238d0",
}


# Representative labels from the Shiori home, library and playback screens.
UI_TEXT = (
    "栞正在打开首页放送表书签匣设置观看历史搜索番剧精选推荐继续观看全部记录"
    "最新更新字幕配音当前筛选热度榜单本周总榜暂时无法加载内容重新加载"
    "请解锁设备后重试读取本地数据暂不支持这个链接可以前往发现页作品或人物"
    "离线下载缓存分享收藏进度语言清晰度音轨播放剧集删除管理暂停详情评分"
)
# Distinct extra Han glyphs read from the source faces by FreeType 2.13.2
# when first rendering 栞 at 17 ppem with FT_LOAD_TARGET_LIGHT.
HINT_SAMPLES = (
    "个为主些人他以们你來個們军到同和因地大它对對就已席想意愿我既时星是時景會有来民"
    "為照现現理生用田當看着置者能自舰著裡要說说軍过还这进這進過道還那配里開雷露面顾齊"
)


def layout(font: TTFont) -> bytes:
    out = BytesIO()
    font.saveXML(out, tables=["GPOS", "GSUB"])
    return out.getvalue()


def movable_ids(font: TTFont) -> list[int]:
    # Only independent Han glyphs with a single Unicode mapping are eligible.
    # Keep IDs fixed for layout, variation sequences and composite references.
    cmap = font.getBestCmap()
    count = Counter(cmap.values())
    fixed = set(re.findall(r"[a-zA-Z0-9_.-]+", layout(font).decode()))
    for table in font["cmap"].tables:
        if table.format == 14:
            for records in table.uvsDict.values():
                for cp, name in records:
                    fixed.update((cmap[cp], name))
    glyf = font["glyf"]
    for name, glyph in glyf.glyphs.items():
        if glyph.isComposite():
            fixed.add(name)
            fixed.update(glyph.getComponentNames(glyf))
    return sorted(
        font.getGlyphID(name)
        for cp, name in cmap.items()
        if (0x3400 <= cp <= 0x9FFF or 0x20000 <= cp <= 0x3FFFF)
        and count[name] == 1
        and name not in fixed
    )


# DEFLATE can reference matches in the previous 32 KiB. Very common
# sequences have little value in deciding which glyph to place next.
GROUP_LIMIT = 192
WEIGHTS = [0] + [isqrt(65536 // n) for n in range(1, GROUP_LIMIT + 1)]


@dataclass
class Match:
    remaining: list[int]
    size: int
    active: int = 0


def shared_sequences(glyphs: list[bytes], movable: list[int]) -> list[list[Match]]:
    # Index every 5-byte sequence after each header. Store singletons as
    # integers to keep peak memory down until we find a second occurrence.
    sequences = {}
    for index in movable:
        data = glyphs[index]
        for offset in range(10, len(data) - 4):
            token = data[offset : offset + 5]
            group = sequences.get(token)
            if group is None:
                sequences[token] = index
            elif isinstance(group, int):
                if group != index:
                    sequences[token] = (group, index)
            elif len(group) <= GROUP_LIMIT and group[-1] != index:
                sequences[token] = group + (index,)

    groups = Counter(
        group
        for group in sequences.values()
        if isinstance(group, tuple) and len(group) <= GROUP_LIMIT
    )
    del sequences
    matches = [[] for _ in glyphs]
    for members, size in groups.items():
        match = Match(list(members), size)
        for i in members:
            matches[i].append(match)
    return matches


def glyph_data(font: TTFont) -> dict[str, bytes]:
    data = font.reader["glyf"]
    offsets = font["loca"].locations
    return {name: data[offsets[i] : offsets[i + 1]] for i, name in enumerate(font.getGlyphOrder())}


def glyph_order(font: TTFont) -> list[str]:
    names = font.getGlyphOrder()
    glyphs = list(glyph_data(font).values())
    movable = movable_ids(font)
    matches = shared_sequences(glyphs, movable)
    slots = set(movable)
    scores = [-1] * len(names)
    # Partially normalize for each glyph's total number of potential matches,
    # so long glyphs do not monopolize the window. Use only integer arithmetic.
    # At 20,000 points of potential matches the factor is 256 (8-bit
    # fractional precision). The offset bounds it for low-scoring glyphs.
    scale = [0] * len(names)
    for i in movable:
        scores[i] = 0
        total = sum(m.size * WEIGHTS[len(m.remaining) - 1] for m in matches[i])
        scale[i] = isqrt(256**2 * 25_000 // (5_000 + total))

    def update(index: int, delta: int) -> None:
        for match in matches[index]:
            before = WEIGHTS[len(match.remaining)] if match.active else 0
            match.active += delta
            if delta > 0:
                match.remaining.remove(index)
            # Prioritize matches with fewer unplaced glyphs left in the group.
            after = WEIGHTS[len(match.remaining)] if match.active else 0
            if before != after:
                change = (after - before) * match.size
                for j in match.remaining:
                    scores[j] += change * scale[j]

    # Greedily keep matching glyphs inside DEFLATE's 32 KiB history. Leave
    # room for the next glyph. Ties always prefer the lowest original ID.
    recent = deque()
    size = 0
    order = []
    for i in range(len(names)):
        if i in slots:
            i = scores.index(max(scores))
            scores[i] = -1
        order.append(names[i])
        recent.append(i)
        size += len(glyphs[i])
        update(i, 1)
        while size > 31_000:
            old = recent.popleft()
            size -= len(glyphs[old])
            update(old, -1)
    # Keep the first screen and auto-hint probes on nearby pages on hosts
    # that memory-map the TTF. This stable partition leaves all fixed IDs alone.
    cmap = font.getBestCmap()
    hot = {cmap[ord(c)] for c in UI_TEXT + HINT_SAMPLES}
    clustered = sorted((order[i] for i in movable), key=lambda name: name not in hot)
    for i, name in zip(movable, clustered):
        order[i] = name
    return order


def mappings(font: TTFont) -> list[tuple]:
    return [
        (
            t.platformID,
            t.platEncID,
            t.format,
            t.language,
            t.cmap,
            getattr(t, "uvsDict", {}),
        )
        for t in font["cmap"].tables
    ]


def verify(original: TTFont, output: BytesIO, order: list[str]) -> None:
    output.seek(0)
    result = TTFont(output, lazy=True, checkChecksums=2)
    if result.keys() != original.keys() or result["post"].formatType != 3.0:
        raise ValueError("Unexpected OpenType table layout")
    for tag in original.reader.tables:
        before, after = original.reader[tag], result.reader[tag]
        if tag in {"name", "cmap", "glyf", "loca", "hmtx", "vmtx"}:
            continue
        if tag == "post":
            before, after = before[4:32], after[4:]
        if tag == "head":
            # Exclude only checkSumAdjustment from this comparison.
            before, after = before[:8] + before[12:], after[:8] + after[12:]
        if before != after:
            raise ValueError(f"Unexpected change to table {tag}")

    # Decode the new glyph IDs with their original names for semantic checks.
    result.setGlyphOrder(order)
    if layout(original) != layout(result):
        raise ValueError("Changed glyph references in OpenType layout")
    for tag in ("hmtx", "vmtx"):
        if original[tag].metrics != result[tag].metrics:
            raise ValueError(f"Changed metrics in {tag}")
    if mappings(original) != mappings(result):
        raise ValueError("Changed Unicode or variation sequence mapping")
    if glyph_data(original) != glyph_data(result):
        raise ValueError("Changed raw glyph record")


def prepare(source: Path, style: str) -> bytes:
    data = (source / f"LXGWWenKaiLite-{style}.ttf").read_bytes()
    if hashlib.sha256(data).hexdigest() != SOURCE_SHA256[style]:
        raise ValueError(f"Unexpected source for {style}. Use the pinned v1.530 TTF.")
    original = TTFont(BytesIO(data), lazy=True)
    order = glyph_order(original)

    # Decode the ID-dependent tables before reordering. Keeping glyphs lazy
    # preserves their original byte encoding, including any hint instructions.
    font = TTFont(BytesIO(data), lazy=True, recalcTimestamp=False, recalcBBoxes=False)
    for table in font["cmap"].tables:
        _ = table.cmap
    for tag in ("glyf", "hmtx", "vmtx"):
        _ = font[tag]
    font.setGlyphOrder(order)
    font["post"].formatType = 3.0
    family = "Shiori Text"
    legacy = f"{family} Medium" if style == "Medium" else family
    # Replace the reserved family name in every locale, retaining the original
    # copyright, designers, license, style and weight records.
    names = {
        1: legacy,
        3: f"{legacy}:Version 1.530",
        4: legacy,
        6: f"ShioriText-{style}",
        16: family,
    }
    for record in font["name"].names:
        if record.nameID in names:
            record.string = names[record.nameID].encode(record.getEncoding())

    output = BytesIO()
    font.save(output, reorderTables=False)
    verify(original, output, order)
    return output.getvalue()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Path to the upstream fonts/TTF")
    parser.add_argument("--check", action="store_true", help="Verify without writing")
    args = parser.parse_args()
    target = Path(__file__).resolve().parents[1] / "assets/fonts"
    faces = {style: prepare(args.source, style) for style in SOURCE_SHA256}
    for style, data in faces.items():
        path = target / f"ShioriText-{style}.ttf"
        if args.check:
            if path.read_bytes() != data:
                raise SystemExit(f"Regenerated font differs from {path}")
        else:
            path.write_bytes(data)
        print(f"{hashlib.sha256(data).hexdigest()}  {path.name}")


if __name__ == "__main__":
    main()
