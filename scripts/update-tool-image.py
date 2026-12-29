#!/usr/bin/env python3
"""Complete one yq or BusyBox update on a fresh chart branch (also after Dependabot)."""
import argparse
import json
import re
import subprocess
from pathlib import Path

CHART = Path(__file__).resolve().parents[1] / "charts/typemill"
TOOLS = {
    "yq": ("mikefarah/yq", "ai.initContainer.image", "ai_config_test.yaml"),
    "busybox": ("busybox", "tests.image", "test_connection_test.yaml"),
}


def read_yaml(path, expr):
    return json.loads(subprocess.check_output(["yq", "-o=json", expr, path]))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tool", choices=TOOLS)
    parser.add_argument("tag", help="numeric x.y.z release")
    args = parser.parse_args()
    repo, key, suite = TOOLS[args.tool]
    tag = args.tag
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", tag):
        parser.error("expected a release tag in x.y.z format")

    chart = CHART / "Chart.yaml"
    values = CHART / "values.yaml"
    docs = CHART / "README.md"
    test = CHART / "tests" / suite
    image = read_yaml(values, "." + key)
    version = read_yaml(chart, ".version")
    major, minor, patch = version.split(".")
    new_version = f"{major}.{minor}.{int(patch) + 1}"
    images = read_yaml(chart, '.annotations."artifacthub.io/images" | from_yaml')
    old_ref, = [item["image"] for item in images if item["name"] == args.tool]
    old_repo, old_tag = old_ref.rsplit(":", 1)
    if old_repo != repo or image["repository"] != repo or image["tag"] not in (old_tag, tag):
        parser.error("unexpected repository or conflicting tag change")

    hub_repo = repo if "/" in repo else "library/" + repo
    url = f"https://hub.docker.com/v2/repositories/{hub_repo}/tags/{tag}"
    data = json.loads(subprocess.check_output(["curl", "-fsSL", "--retry", "3", url]))
    digest = data["digest"]
    platforms = {p["architecture"] for p in data["images"] if p["os"] == "linux"}
    if (data["name"] != tag or not re.fullmatch(r"sha256:[0-9a-f]{64}", digest)
            or not {"amd64", "arm64"} <= platforms or any(p["digest"] == digest for p in data["images"])):
        parser.error("expected a multi-platform index with Linux amd64 and arm64")
    if old_tag == tag and image["digest"] == digest and image["tag"] == tag:
        print("Already up to date")
        return

    # Preserve comments, formatting and old release notes. Check every edit before writing.
    edits = {}

    def replace(path, pattern, replacement, expected=1):
        content = edits.get(path, path.read_text())
        updated, count = re.subn(pattern, replacement, content, flags=re.MULTILINE)
        if count != expected:
            parser.error(f"{path.name}: expected {expected} matches for {pattern}, found {count}")
        edits[path] = updated

    ref = f"{repo}:{tag}"
    replace(values, rf'^( +repository: {re.escape(repo)}\n(?: +#.*\n)* +tag: )"[^"]+"$', rf'\g<1>"{tag}"')
    replace(values, re.escape(image["digest"]), digest)
    replace(chart, rf"^version: {re.escape(version)}$", f"version: {new_version}")
    replace(chart, rf"^      image: {re.escape(old_ref)}$", f"      image: {ref}")
    replace(chart, r'  artifacthub.io/containsSecurityUpdates: "(true|false)"',
            '  artifacthub.io/containsSecurityUpdates: "false"')
    replace(chart, r"^  artifacthub\.io/changes: \|\n(?:    .*\n)+",
            f"  artifacthub.io/changes: |\n    - kind: changed\n      description: Refresh {ref} and its multi-platform digest\n")
    replace(test, re.escape(repo + "@" + image["digest"]), repo + "@" + digest)
    if args.tool == "yq":
        replace(test, rf"^          value: {re.escape(old_ref)}$", f"          value: {ref}")
    else:
        replace(CHART / "templates/_helpers.tpl", rf'\$image.tag \| default "{re.escape(old_tag)}"',
                f'$image.tag | default "{tag}"')
    replace(docs, rf"^(\| `{re.escape(key)}\.tag` \| [^|]+ \| )`{re.escape(old_tag)}` \|$", rf"\g<1>`{tag}` |")
    replace(docs, rf"^  --version {re.escape(version)} ", f"  --version {new_version} ", 2)
    for path, content in edits.items():
        path.write_text(content)
    print(f"Chart {new_version} — {ref}@{digest}")


if __name__ == "__main__":
    main()
