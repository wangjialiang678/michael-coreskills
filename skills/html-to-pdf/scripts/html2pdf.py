#!/usr/bin/env python3
"""html2pdf.py — 用 Playwright 驱动本机 Chrome 把 HTML 渲染成 PDF。

两种模式：
  continuous (默认)  单页连续长图 PDF：页高 = 内容总高，无分页、无中间留白。
                     适合飞书 / 手机查看与转发。用 screen 媒体渲染（保留网页版距/字号）。
  a4                标准 A4 分页 PDF：适合打印。用 print 媒体 + 页边距。

用法：
  python3 html2pdf.py 输入.html 输出.pdf [--mode continuous|a4] [--width 800] [--scale 2] [--margin 14mm]

依赖：pip 安装的 playwright（无需 `playwright install`，本脚本优先用系统已装的
      Chrome/Chromium/Edge 作为 executable_path）。
"""
import sys
import os
import argparse
from playwright.sync_api import sync_playwright

CHROME_CANDIDATES = [
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
    "/usr/bin/google-chrome",
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser",
]


def find_chrome():
    for p in CHROME_CANDIDATES:
        if os.path.exists(p):
            return p
    return None  # 回退到 playwright 自带 chromium（需 `playwright install chromium`）


def main():
    ap = argparse.ArgumentParser(description="HTML -> PDF (continuous or A4)")
    ap.add_argument("input", help="输入 HTML 文件路径")
    ap.add_argument("output", help="输出 PDF 文件路径")
    ap.add_argument("--mode", choices=["continuous", "a4"], default="continuous")
    ap.add_argument("--width", type=int, default=800, help="连续模式页宽(px)")
    ap.add_argument("--scale", type=float, default=2, help="device scale factor，越大越清晰")
    ap.add_argument("--margin", default="14mm", help="A4 模式页边距")
    args = ap.parse_args()

    src = os.path.abspath(args.input)
    out = os.path.abspath(args.output)
    if not os.path.exists(src):
        sys.exit(f"输入文件不存在: {src}")
    url = "file://" + src

    chrome = find_chrome()
    with sync_playwright() as pw:
        launch = {"headless": True}
        if chrome:
            launch["executable_path"] = chrome
        browser = pw.chromium.launch(**launch)

        if args.mode == "continuous":
            page = browser.new_page(
                viewport={"width": args.width, "height": 1200},
                device_scale_factor=args.scale,
            )
            page.goto(url, wait_until="networkidle")
            page.emulate_media(media="screen")
            try:
                page.evaluate("document.fonts.ready")
            except Exception:
                pass
            page.wait_for_timeout(400)
            height = page.evaluate("Math.ceil(document.body.scrollHeight)")
            # 关键：中和 HTML 里可能存在的 @page{size:A4}，否则页高会被强制成 A4 -> 仍分页
            page.add_style_tag(content="@page{size:auto;margin:0}")
            page.pdf(
                path=out,
                width=f"{args.width}px",
                height=f"{height + 6}px",
                print_background=True,
                margin={"top": "0", "bottom": "0", "left": "0", "right": "0"},
            )
            print(f"[continuous] {args.width}px x {height}px -> {out}")
        else:
            page = browser.new_page()
            page.goto(url, wait_until="networkidle")
            try:
                page.evaluate("document.fonts.ready")
            except Exception:
                pass
            page.wait_for_timeout(300)
            page.pdf(
                path=out,
                format="A4",
                print_background=True,
                margin={"top": args.margin, "bottom": args.margin,
                        "left": args.margin, "right": args.margin},
            )
            print(f"[a4] -> {out}")
        browser.close()


if __name__ == "__main__":
    main()
