#!/usr/bin/env python3
"""Validate workflow learning indexes, evidence reports, AC matrices and sensitive literals.

Exit codes: 0 = valid, 1 = validation violation, 2 = input/usage error.
Only Python standard library is used. Files are always read as UTF-8/UTF-8-BOM.
"""

import argparse
from dataclasses import dataclass
from pathlib import Path
import re
import sys


ENTRY_RE = re.compile(r"entries/[a-zA-Z0-9._-]+\.md")
LEARNING_ID_RE = re.compile(r"^L-[A-Z0-9-]+$")
STATUS_RE = re.compile(r"^(?:(?:✅|❌|⚠️|⏸️|⏳)\s*)?(PASS|FAIL|BLOCKED|NOT_RUN|N/A)$", re.I)
VERDICT_RE = re.compile(
    r"(?:总体裁定|最终裁定|质量门禁结论|裁定|结论|verdict)\s*[:：]?\s*"
    r"(?:\*\*)?\s*(APPROVE|PASS|FAIL|BLOCKED)\b",
    re.I,
)
NONZERO_FAILURE_RES = (
    re.compile(r"\b[1-9]\d*\s+(?:tests?\s+)?(?:fail|failed|failure|failures)\b", re.I),
    re.compile(r"[1-9]\d*\s*(?:个|条|项)?\s*(?:失败|未通过)"),
)
PASS_SIGNAL_RE = re.compile(r"✅|\bPASS\b", re.I)
AC_RE = re.compile(r"^(?:REQ-[A-Z0-9-]+\s*/\s*)?AC-[A-Z0-9]+(?:-[A-Z0-9]+)+$", re.I)
SENSITIVE_PATTERNS = (
    ("IPv4 地址", re.compile(r"(?:[0-9]{1,3}\.){3}[0-9]{1,3}")),
    ("私钥内容", re.compile(r"BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY")),
    ("URI 内嵌凭据", re.compile(r"[a-zA-Z]+://[^\s/]+:[^\s/@]+@")),
    ("个人用户目录", re.compile(r"[a-zA-Z]:[\\/]Users[\\/]")),
)


@dataclass(frozen=True)
class Issue:
    path: Path
    line: int
    message: str

    def format(self, base=None):
        display = self.path
        if base is not None:
            try:
                display = self.path.relative_to(base)
            except ValueError:
                pass
        return f"{display}:{self.line}: {self.message}"


def read_lines(path):
    try:
        return path.read_text(encoding="utf-8-sig").splitlines()
    except (OSError, UnicodeError) as exc:
        raise ValueError(f"无法读取 {path}: {exc}") from exc


def require_file(path):
    if not path.is_file():
        raise ValueError(f"文件不存在: {path}")


def table_cells(line):
    stripped = line.strip()
    if not (stripped.startswith("|") and stripped.endswith("|")):
        return None
    cells = [cell.strip() for cell in stripped.strip("|").split("|")]
    if cells and all(re.fullmatch(r":?-{3,}:?", cell.replace(" ", "")) for cell in cells):
        return None
    return cells


def status_in_cell(cell):
    normalized = cell.strip()
    match = STATUS_RE.fullmatch(normalized)
    if match:
        return match.group(1).upper()
    method_match = re.fullmatch(
        r"(?:AUTO|MANUAL)\s*/\s*(PASS|FAIL|BLOCKED|NOT_RUN|N/A)", normalized, re.I
    )
    return method_match.group(1).upper() if method_match else None


def validate_learning(root):
    index = root / "docs/learning/LEARNING.md"
    require_file(index)
    issues = []
    seen_ids = {}
    seen_entries = {}
    count = 0
    for line_number, line in enumerate(read_lines(index), 1):
        cells = table_cells(line)
        if not cells:
            continue
        learning_id = cells[0]
        if LEARNING_ID_RE.fullmatch(learning_id):
            if learning_id in seen_ids:
                issues.append(Issue(index, line_number, f"经验编号 {learning_id} 与第 {seen_ids[learning_id]} 行重复"))
            else:
                seen_ids[learning_id] = line_number
        for match in ENTRY_RE.finditer(line):
            count += 1
            relative = match.group(0)
            target = root / "docs/learning" / relative
            if not target.is_file():
                issues.append(Issue(index, line_number, f"经验索引悬空引用: {relative}"))
            if relative in seen_entries:
                issues.append(Issue(index, line_number, f"经验文件重复登记: {relative}，首次位于第 {seen_entries[relative]} 行"))
            else:
                seen_entries[relative] = line_number
    return issues, f"learning: {count} 条索引已检查"


def validate_report(path):
    require_file(path)
    issues = []
    unfinished = []
    for line_number, line in enumerate(read_lines(path), 1):
        cells = table_cells(line)
        if cells:
            statuses = [status for cell in cells if (status := status_in_cell(cell)) is not None]
            if any(NONZERO_FAILURE_RE.search(line) for NONZERO_FAILURE_RE in NONZERO_FAILURE_RES) and PASS_SIGNAL_RE.search(line):
                issues.append(Issue(path, line_number, "同一检查包含非零失败计数，却标记为 PASS/成功"))
            for status in statuses:
                if status in {"FAIL", "BLOCKED", "NOT_RUN"}:
                    unfinished.append((line_number, status))
                elif status == "N/A":
                    status_index = next(i for i, cell in enumerate(cells) if status_in_cell(cell) == "N/A")
                    reasons = [
                        cell for cell in cells[status_index + 1:]
                        if cell not in {"", "-", "—", "N/A"}
                    ]
                    if not reasons:
                        issues.append(Issue(path, line_number, "N/A 缺少不适用理由"))
            continue
        verdict = VERDICT_RE.search(line)
        if verdict and verdict.group(1).upper() in {"PASS", "APPROVE"} and unfinished:
            details = ", ".join(f"第 {line_no} 行 {status}" for line_no, status in unfinished)
            issues.append(Issue(path, line_number, f"总体 PASS/APPROVE 与未完成检查冲突: {details}"))
    return issues, f"report: {path.name} 已检查"


def validate_ac_matrix(path):
    require_file(path)
    issues = []
    count = 0
    for line_number, line in enumerate(read_lines(path), 1):
        cells = table_cells(line)
        if not cells or not AC_RE.fullmatch(cells[0]):
            continue
        count += 1
        ac_id = cells[0]
        if not any(re.fullmatch(r"AUTO|MANUAL", cell, re.I) for cell in cells[1:]):
            issues.append(Issue(path, line_number, f"{ac_id} 缺少 AUTO/MANUAL 验证方式"))
        if not any(status_in_cell(cell) in {"PASS", "FAIL", "BLOCKED", "NOT_RUN", "N/A"} for cell in cells[1:]):
            issues.append(Issue(path, line_number, f"{ac_id} 缺少明确验证状态"))
    return issues, f"ac: {path.name} 的 {count} 条 AC 已检查"


def validate_sensitive(path):
    require_file(path)
    issues = []
    for line_number, line in enumerate(read_lines(path), 1):
        for label, pattern in SENSITIVE_PATTERNS:
            if pattern.search(line):
                issues.append(Issue(path, line_number, f"检测到敏感字面量类别: {label}，请替换为脱敏占位符"))
    return issues, f"sensitive: {path.name} 已检查"


def run_checks(checks, base=None):
    all_issues = []
    summaries = []
    for validator, path in checks:
        issues, summary = validator(path)
        all_issues.extend(issues)
        summaries.append(summary)
    for issue in all_issues:
        print(f"FAIL {issue.format(base)}")
    if all_issues:
        print(f"FAIL: 共 {len(all_issues)} 个校验问题")
        return 1
    for summary in summaries:
        print(f"PASS {summary}")
    return 0


def all_checks(root):
    checks = [(validate_learning, root)]
    report_dir = root / "docs/reports"
    reports = sorted(
        path for path in report_dir.glob("*.md") if path.name.lower() != "readme.md"
    ) if report_dir.is_dir() else []
    checks.extend((validate_report, path) for path in reports)
    ac_matrix = report_dir / "test-coverage-matrix.md"
    if ac_matrix.is_file():
        checks.append((validate_ac_matrix, ac_matrix))
    learning_dir = root / "docs/learning"
    sensitive_files = []
    if learning_dir.is_dir():
        sensitive_files.extend(sorted(learning_dir.glob("LEARNING.md")))
        sensitive_files.extend(sorted((learning_dir / "entries").glob("*.md")))
    sensitive_files.extend(reports)
    checks.extend((validate_sensitive, path) for path in sensitive_files)
    return checks


def build_parser():
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)
    for command in ("learning", "all"):
        sub = subparsers.add_parser(command)
        sub.add_argument("--root", type=Path, default=Path.cwd())
    for command in ("report", "ac", "sensitive"):
        sub = subparsers.add_parser(command)
        sub.add_argument("paths", type=Path, nargs="+")
    return parser


def main(argv=None):
    args = build_parser().parse_args(argv)
    try:
        if args.command == "learning":
            return run_checks([(validate_learning, args.root)], base=args.root)
        if args.command == "all":
            return run_checks(all_checks(args.root), base=args.root)
        validators = {
            "report": validate_report,
            "ac": validate_ac_matrix,
            "sensitive": validate_sensitive,
        }
        validator = validators[args.command]
        return run_checks([(validator, path) for path in args.paths])
    except ValueError as exc:
        print(f"ERROR {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
