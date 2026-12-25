#!/usr/bin/env python3
"""生成 Sonl 原创应用图标（Android 旧版 / 自适应 / 单色主题图标）。

设计：粉色渐变圆角底 + 白色云朵聊天气泡 + 三个粉色“正在输入”圆点。
仅依赖 Pillow：python tool/generate_icon.py
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "app" / "android" / "app" / "src" / "main" / "res"
OUT_PREVIEW = ROOT / "out" / "icon_preview.png"

# 逻辑画布 1024，内部以 3x 超采样绘制后 LANCZOS 缩放。
LOGICAL = 1024
SS = 3
WORK = LOGICAL * SS

# 品牌粉色渐变（左上 → 右下）。
GRADIENT_STOPS: list[tuple[float, tuple[int, int, int]]] = [
    (0.0, (255, 154, 187)),
    (0.48, (240, 98, 146)),
    (1.0, (224, 69, 123)),
]
DOT_COLORS = [(255, 127, 165), (240, 98, 146), (217, 60, 112)]

# 云朵聊天气泡几何（以图形中心为原点、1024 逻辑坐标系）。
CLOUD_CIRCLES = [
    (0, -104, 150),      # 顶部云团
    (-152, -18, 112),    # 左侧云团
    (154, 10, 104),      # 右侧云团
]
CLOUD_BODY = (-272, -54, 272, 150, 100)  # x0, y0, x1, y1, radius
CLOUD_TAIL = [(-188, 112), (-272, 226), (-84, 148)]
CLOUD_TAIL_CIRCLES = [(-188, 112, 26), (-272, 226, 22), (-84, 148, 28)]
DOTS = [(-108, 34, 40), (0, 34, 42), (108, 34, 40)]

# 图形包围盒中心相对原点的偏移，用于在图标中居中。
GLYPH_OFFSET = (11, 3)

# 不同场景下图形缩放：旧版图标更饱满；自适应前景留在 66dp 安全区内。
LEGACY_GLYPH_SCALE = 1.12
ADAPTIVE_GLYPH_SCALE = 0.83


def _lerp(a: tuple[int, int, int], b: tuple[int, int, int], t: float):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def _gradient_color(t: float) -> tuple[int, int, int]:
    t = min(max(t, 0.0), 1.0)
    for idx in range(len(GRADIENT_STOPS) - 1):
        t0, c0 = GRADIENT_STOPS[idx]
        t1, c1 = GRADIENT_STOPS[idx + 1]
        if t <= t1:
            local = (t - t0) / (t1 - t0) if t1 > t0 else 0.0
            return _lerp(c0, c1, local)
    return GRADIENT_STOPS[-1][1]


def diagonal_gradient(size: int) -> Image.Image:
    """生成左上到右下的三色渐变（小图插值后放大，低频渐变足够平滑）。"""
    small = 160
    img = Image.new("RGB", (small, small))
    px = img.load()
    for y in range(small):
        for x in range(small):
            px[x, y] = _gradient_color((x + y) / (2 * (small - 1)))
    return img.resize((size, size), Image.Resampling.BICUBIC).convert("RGBA")


def _background_canvas(size: int) -> Image.Image:
    """渐变底 + 柔和光晕，作为整块背景（无圆角）。"""
    img = diagonal_gradient(size)
    u = size / LOGICAL

    # 左上柔光
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse(
        [
            (60 - 360) * u,
            (-40 - 360) * u,
            (60 + 360) * u,
            (-40 + 360) * u,
        ],
        fill=(255, 255, 255, 42),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(110 * u))
    img = Image.alpha_composite(img, glow)

    # 右下柔和加深
    shade = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shade)
    sd.ellipse(
        [
            (860 - 380) * u,
            (900 - 380) * u,
            (860 + 380) * u,
            (900 + 380) * u,
        ],
        fill=(150, 20, 70, 46),
    )
    shade = shade.filter(ImageFilter.GaussianBlur(120 * u))
    return Image.alpha_composite(img, shade)


def _cloud_mask(size: int, glyph_scale: float) -> Image.Image:
    """云朵聊天气泡的 alpha 蒙版（不含圆点）。"""
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    u = size / LOGICAL
    ox, oy = GLYPH_OFFSET

    def tx(x: float) -> float:
        return (512 + (x + ox) * glyph_scale) * u

    def ty(y: float) -> float:
        return (512 + (y + oy) * glyph_scale) * u

    def circle(cx: float, cy: float, r: float) -> None:
        rr = r * glyph_scale * u
        x = tx(cx)
        y = ty(cy)
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=255)

    # 云团
    for cx, cy, r in CLOUD_CIRCLES:
        circle(cx, cy, r)

    # 云朵底部圆角矩形主体
    x0, y0, x1, y1, radius = CLOUD_BODY
    d.rounded_rectangle(
        [tx(x0), ty(y0), tx(x1), ty(y1)],
        radius=radius * glyph_scale * u,
        fill=255,
    )

    # 聊天气泡尾巴（多边形 + 顶点圆角）
    d.polygon([(tx(x), ty(y)) for x, y in CLOUD_TAIL], fill=255)
    for cx, cy, r in CLOUD_TAIL_CIRCLES:
        circle(cx, cy, r)

    return mask


def _dot_positions(size: int, glyph_scale: float) -> list[tuple[float, float, float]]:
    u = size / LOGICAL
    ox, oy = GLYPH_OFFSET
    result = []
    for cx, cy, r in DOTS:
        result.append(
            (
                (512 + (cx + ox) * glyph_scale) * u,
                (512 + (cy + oy) * glyph_scale) * u,
                r * glyph_scale * u,
            )
        )
    return result


def _glyph_rgba(
    size: int,
    glyph_scale: float,
    *,
    monochrome: bool = False,
) -> Image.Image:
    """返回带透明底的云朵图形层。monochrome 时圆点为镂空。"""
    cloud = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    cloud.putalpha(_cloud_mask(size, glyph_scale))

    if monochrome:
        # 将圆点从 alpha 蒙版中擦除（透明镂空），主题色由系统着色。
        alpha = cloud.getchannel("A")
        hole = Image.new("L", (size, size), 0)
        hd = ImageDraw.Draw(hole)
        for cx, cy, r in _dot_positions(size, glyph_scale):
            hd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=255)
        alpha = Image.composite(Image.new("L", (size, size), 0), alpha, hole)
        cloud.putalpha(alpha)
        return cloud

    image = cloud.copy()
    d = ImageDraw.Draw(image)
    for (cx, cy, r), color in zip(_dot_positions(size, glyph_scale), DOT_COLORS):
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*color, 255))
    return image


def _with_legacy_shadow(canvas: Image.Image, glyph_scale: float) -> Image.Image:
    """在旧版图标背景上叠加云朵柔和投影与白色图形。"""
    size = canvas.width
    u = size / LOGICAL
    mask = _cloud_mask(size, glyph_scale)

    shadow_alpha = mask.point(lambda v: int(v * 0.30))
    shadow = Image.new("RGBA", (size, size), (138, 18, 62, 0))
    shadow.putalpha(shadow_alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(40 * u))

    shifted = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    shifted.paste(shadow, (0, round(30 * u)), shadow)
    composed = Image.alpha_composite(canvas, shifted)
    return Image.alpha_composite(composed, _glyph_rgba(size, glyph_scale))


def _rounded_mask(size: int, radius_ratio: float) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    radius = round(size * radius_ratio)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=255)
    return mask


def _circular_mask(size: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse([0, 0, size - 1, size - 1], fill=255)
    return mask


def _legacy_master(round_icon: bool) -> Image.Image:
    """1024 母版：渐变底 + 云朵，旧版圆角方形或圆形裁切。"""
    base = _background_canvas(WORK)
    icon = _with_legacy_shadow(base, LEGACY_GLYPH_SCALE)
    mask = _circular_mask(WORK) if round_icon else _rounded_mask(WORK, 0.225)
    icon.putalpha(mask)
    return icon.resize((LOGICAL, LOGICAL), Image.Resampling.LANCZOS)


def _adaptive_background_master() -> Image.Image:
    return _background_canvas(LOGICAL)


def _adaptive_foreground_master(monochrome: bool = False) -> Image.Image:
    layer = _glyph_rgba(WORK, ADAPTIVE_GLYPH_SCALE, monochrome=monochrome)
    return layer.resize((LOGICAL, LOGICAL), Image.Resampling.LANCZOS)


def _save_density_set(
    res_dir: Path,
    name: str,
    master: Image.Image,
    sizes: dict[str, int],
) -> None:
    for density, px in sizes.items():
        folder = res_dir / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        resized = master.resize((px, px), Image.Resampling.LANCZOS)
        resized.save(folder / f"{name}.png", optimize=True)


LEGACY_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}
ADAPTIVE_SIZES = {
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
"""

ADAPTIVE_XML_MONOCHROME = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""


def _write_adaptive_xml(res_dir: Path, name: str) -> None:
    # API 26+ 自适应图标（无 monochrome 属性）
    v26 = res_dir / "mipmap-anydpi-v26"
    v26.mkdir(parents=True, exist_ok=True)
    (v26 / f"{name}.xml").write_text(ADAPTIVE_XML, encoding="utf-8", newline="\n")

    # API 33+ 增加系统主题单色图标
    v33 = res_dir / "mipmap-anydpi-v33"
    v33.mkdir(parents=True, exist_ok=True)
    (v33 / f"{name}.xml").write_text(
        ADAPTIVE_XML_MONOCHROME, encoding="utf-8", newline="\n"
    )


def _circle_mask(size: int) -> Image.Image:
    return _circular_mask(size)


def _build_preview(
    legacy: Image.Image,
    adaptive_bg: Image.Image,
    adaptive_fg: Image.Image,
    mono_fg: Image.Image,
) -> Image.Image:
    """在浅/深卡片上展示旧版图标、圆形自适应图标与主题单色图标。"""
    tile = 320
    pad = 40
    gap = 36
    width = pad * 2 + tile * 3 + gap * 2
    height = 56 + tile + 28 + 44 + 92 + 164 + 36
    sheet = Image.new("RGBA", (width, height), (255, 246, 249, 255))
    d = ImageDraw.Draw(sheet)

    def rounded_icon(src: Image.Image, size: int) -> Image.Image:
        icon = src.resize((size, size), Image.Resampling.LANCZOS)
        icon.putalpha(_rounded_mask(size, 0.225))
        return icon

    def adaptive_tile(
        bg: Image.Image,
        fg: Image.Image,
        size: int,
    ) -> Image.Image:
        bg_resized = bg.resize((size, size), Image.Resampling.LANCZOS)
        fg_resized = fg.resize((size, size), Image.Resampling.LANCZOS)
        composed = Image.alpha_composite(bg_resized, fg_resized)
        mask = _circle_mask(size)
        composed.putalpha(mask)
        return composed

    def themed_tile(
        fg: Image.Image,
        size: int,
        tint: tuple[int, int, int],
    ) -> Image.Image:
        """模拟 Android 13 主题图标：深色圆角底 + 系统着色的单色前景。"""
        r, g, b = tint
        layer = fg.resize((size, size), Image.Resampling.LANCZOS)
        tinted = Image.merge(
            "RGBA",
            (
                Image.new("L", layer.size, r),
                Image.new("L", layer.size, g),
                Image.new("L", layer.size, b),
                layer.getchannel("A"),
            ),
        )
        card = Image.new("RGBA", (size, size), (42, 36, 40, 255))
        card.putalpha(_rounded_mask(size, 0.225))
        return Image.alpha_composite(card, tinted)

    top = 56
    # 1. 旧版圆角方形
    sheet.alpha_composite(rounded_icon(legacy, tile), (pad, top))
    # 2. 自适应圆形（浅色桌面）
    sheet.alpha_composite(adaptive_tile(adaptive_bg, adaptive_fg, tile), (pad + tile + gap, top))
    # 3. 深色卡片上的主题单色图标（镂空圆点由系统着色）
    sheet.alpha_composite(
        themed_tile(mono_fg, tile, (255, 217, 228)),
        (pad + (tile + gap) * 2, top),
    )

    # 阶段标题
    try:
        from PIL import ImageFont

        font = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 22)
    except Exception:  # pragma: no cover - 非 Windows 环境退回默认字体
        font = None
    labels = ["旧版图标（圆角方形）", "自适应图标（圆形遮罩）", "Android 13 主题图标（单色）"]
    for i, label in enumerate(labels):
        x = pad + (tile + gap) * i
        d.text((x + 4, top + tile + 28), label, fill=(62, 48, 55, 255), font=font)

    # 底部：小尺寸（48/72/96/144）确认可读性
    tiny_y = top + tile + 28 + 44 + 40
    x = pad
    for px in (48, 72, 96, 144):
        icon = legacy.resize((px, px), Image.Resampling.LANCZOS)
        sheet.alpha_composite(icon, (x, tiny_y))
        d.rectangle(
            [x, tiny_y, x + px - 1, tiny_y + px - 1],
            outline=(240, 200, 215, 255),
        )
        x += px + 24
    d.text(
        (x + 8, tiny_y + 8),
        "48 / 72 / 96 / 144 px 可读性",
        fill=(122, 101, 112, 255),
        font=font,
    )
    return sheet


def main() -> None:
    # 生成母版
    legacy_master = _legacy_master(round_icon=False)
    round_master = _legacy_master(round_icon=True)
    adaptive_bg_master = _adaptive_background_master()
    adaptive_fg_master = _adaptive_foreground_master(monochrome=False)
    mono_fg_master = _adaptive_foreground_master(monochrome=True)

    # 写各密度资源
    _save_density_set(RES, "ic_launcher", legacy_master, LEGACY_SIZES)
    _save_density_set(RES, "ic_launcher_round", round_master, LEGACY_SIZES)
    _save_density_set(RES, "ic_launcher_background", adaptive_bg_master, ADAPTIVE_SIZES)
    _save_density_set(RES, "ic_launcher_foreground", adaptive_fg_master, ADAPTIVE_SIZES)
    _save_density_set(RES, "ic_launcher_monochrome", mono_fg_master, ADAPTIVE_SIZES)

    _write_adaptive_xml(RES, "ic_launcher")
    _write_adaptive_xml(RES, "ic_launcher_round")

    # 预览图（不入库）
    OUT_PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    preview = _build_preview(
        legacy_master, adaptive_bg_master, adaptive_fg_master, mono_fg_master
    )
    preview.save(OUT_PREVIEW, optimize=True)

    print(f"icon resources written under {RES}")
    print(f"preview: {OUT_PREVIEW}")


if __name__ == "__main__":
    main()
