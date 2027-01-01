"""Render a static policy matching the offline text, without scripts or network requests."""
from html import escape
from pathlib import Path

root = Path(__file__).resolve().parents[1]
title, *sections = escape((root/'xiaoya_l0/assets/privacy.txt').read_text().strip()).split('\n\n')
html = f"""<!doctype html>
<html lang="zh-CN"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}</title>
<style>body{{max-width:42em;margin:3em auto;padding:0 1em;font:17px/1.8 system-ui;color:#243950}}h1,h2{{color:#146b60}}h2{{margin-top:1.8em;font-size:1.2em}}</style>
<main><h1>{title}</h1>
"""
for section in sections:
    heading, *paragraphs = section.splitlines()
    html += f'<h2>{heading}</h2>\n' + ''.join(f'<p>{p}</p>\n' for p in paragraphs)
(root/'Docs/privacy.html').write_text(html+'</main></html>\n')
