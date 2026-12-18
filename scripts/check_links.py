"""Check local links and images in tracked Markdown, without network requests."""

import os
from pathlib import PurePosixPath
import posixpath
import subprocess
from urllib.parse import unquote, urlsplit

from markdown_it import MarkdownIt

files = set(os.fsdecode(subprocess.check_output(["git", "ls-files", "-z"])).split("\0"))
files.discard("")
paths = files | {str(parent) for path in files for parent in PurePosixPath(path).parents}
parser = MarkdownIt()
errors = []
for name in sorted(files):
    if not name.lower().endswith(".md"):
        continue
    with open(name, encoding="utf-8") as source:
        for block in parser.parse(source.read()):
            for token in block.children or []:
                target = token.attrGet("href") or token.attrGet("src")
                if not target:
                    continue
                url = urlsplit(target)
                if url.scheme or url.netloc or not url.path:
                    continue
                base = "" if url.path.startswith("/") else posixpath.dirname(name)
                path = posixpath.normpath(posixpath.join(base, unquote(url.path).lstrip("/")))
                if path not in paths and path != ".":
                    errors.append(f"{name}:{block.map[0] + 1}: missing or wrong case: {target}")

if errors:
    raise SystemExit("\n".join(errors))
print("All local Markdown targets are tracked with matching case.")
