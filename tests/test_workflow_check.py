from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / ".skills/quality-gate/scripts/workflow_check.py"


class WorkflowCheckCliTests(unittest.TestCase):
    maxDiff = None

    def run_cli(self, *args):
        return subprocess.run(
            [sys.executable, "-I", str(SCRIPT), *map(str, args)],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )

    def write(self, root, relative, content):
        target = root / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(content, encoding="utf-8")
        return target

    def test_current_repository_learning_index_passes(self):
        result = self.run_cli("learning", "--root", ROOT)
        self.assertEqual(0, result.returncode, result.stdout + result.stderr)
        self.assertIn("PASS", result.stdout)

    def test_learning_index_rejects_missing_and_duplicate_entries(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            self.write(
                root,
                "docs/learning/LEARNING.md",
                """# 经验索引
| 编号 | 触发条件 | 经验文件 | 简述 |
|---|---|---|---|
| L-001 | 测试 | entries/missing.md | 缺失 |
| L-001 | 测试 | entries/present.md | 重复编号 |
""",
            )
            self.write(root, "docs/learning/entries/present.md", "# 有效经验\n")
            result = self.run_cli("learning", "--root", root)
            self.assertEqual(1, result.returncode)
            self.assertIn("missing.md", result.stdout)
            self.assertIn("L-001", result.stdout)

    def test_report_rejects_nonzero_failure_count_marked_pass(self):
        with tempfile.TemporaryDirectory() as directory:
            report = self.write(
                Path(directory),
                "report.md",
                """# 测试报告
| 检查 | 状态 | 计数 |
|---|---|---|
| unit test | ✅ PASS | 315 pass / 1 fail |
""",
            )
            result = self.run_cli("report", report)
            self.assertEqual(1, result.returncode)
            self.assertIn("report.md:4", result.stdout)

    def test_report_rejects_pass_verdict_with_unfinished_checks(self):
        with tempfile.TemporaryDirectory() as directory:
            report = self.write(
                Path(directory),
                "report.md",
                """# 质量门禁
| 关卡 | 状态 |
|---|---|
| 编译 | PASS |
| 真机验证 | NOT_RUN |

## 总体裁定：PASS
""",
            )
            result = self.run_cli("report", report)
            self.assertEqual(1, result.returncode)
            self.assertIn("NOT_RUN", result.stdout)

    def test_report_accepts_honest_fail_and_reasoned_na(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            failed = self.write(
                root,
                "failed.md",
                """# 质量门禁
| 关卡 | 状态 |
|---|---|
| 编译 | FAIL |

## 总体裁定：FAIL
""",
            )
            passed = self.write(
                root,
                "passed.md",
                """# 质量门禁
| 关卡 | 状态 | 理由 |
|---|---|---|
| 事务 | N/A | 本模块无数据库写操作 |

## 总体裁定：PASS
""",
            )
            self.assertEqual(0, self.run_cli("report", failed).returncode)
            self.assertEqual(0, self.run_cli("report", passed).returncode)

    def test_report_requires_na_reason_after_status(self):
        with tempfile.TemporaryDirectory() as directory:
            report = self.write(
                Path(directory),
                "report.md",
                """# 质量门禁
| 关卡 | 状态 |
|---|---|
| 事务 | N/A |

## 总体裁定：PASS
""",
            )
            result = self.run_cli("report", report)
            self.assertEqual(1, result.returncode)
            self.assertIn("N/A", result.stdout)

    def test_ac_matrix_requires_method_and_explicit_status(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            invalid = self.write(
                root,
                "invalid.md",
                """| AC | 验证方式 | 用例 | 状态 |
|---|---|---|---|
| AC-BE-001-01 | AUTO | register success |  |
| AC-APP-001-02 | MANUAL | 真机步骤 | NOT_RUN |
""",
            )
            result = self.run_cli("ac", invalid)
            self.assertEqual(1, result.returncode)
            self.assertIn("AC-BE-001-01", result.stdout)
            valid = self.write(
                root,
                "valid.md",
                """| AC | 验证方式 | 用例 | 状态 |
|---|---|---|---|
| AC-BE-001-01 | AUTO | register success | PASS |
| AC-APP-001-02 | MANUAL | 真机步骤 | NOT_RUN |
""",
            )
            self.assertEqual(0, self.run_cli("ac", valid).returncode)

    def test_sensitive_scan_rejects_private_literals_but_allows_placeholders(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            unsafe = self.write(root, "unsafe.md", "测试环境：192.168.10.20\n")
            safe = self.write(root, "safe.md", "测试环境：[环境代号]\n")
            self.assertEqual(1, self.run_cli("sensitive", unsafe).returncode)
            self.assertEqual(0, self.run_cli("sensitive", safe).returncode)

    def test_missing_input_returns_usage_error(self):
        with tempfile.TemporaryDirectory() as directory:
            result = self.run_cli("report", Path(directory) / "missing.md")
            self.assertEqual(2, result.returncode)


if __name__ == "__main__":
    unittest.main()
