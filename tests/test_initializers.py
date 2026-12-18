from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class InitializerEndToEndTests(unittest.TestCase):
    maxDiff = None

    def run_initializer(self, script_name, runner):
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory)
            script = workspace / script_name
            shutil.copy2(ROOT / script_name, script)
            flag = "-SkipSuperpowers" if script_name.endswith(".ps1") else "--skip-superpowers"
            command = [*runner, str(script), flag]
            first = subprocess.run(command, capture_output=True, text=True, encoding="utf-8", errors="replace", check=False, timeout=60)
            self.assertEqual(0, first.returncode, first.stdout + first.stderr)
            self.assertNotIn("运行 npx", first.stdout)

            context = (workspace / ".claude/project-context.md").read_text(encoding="utf-8-sig")
            expected_context = (ROOT / ".claude/project-context.md").read_text(encoding="utf-8-sig")
            self.assertEqual(expected_context.strip(), context.strip())

            learning = (workspace / "docs/learning/LEARNING.md").read_text(encoding="utf-8-sig")
            self.assertNotIn("entries/platform-split-traps.md", learning)
            self.assertIn("索引中的文件路径必须存在", learning)
            self.assertTrue((workspace / ".skills/quality-gate/scripts").is_dir())

            claude = (workspace / "CLAUDE.md").read_text(encoding="utf-8-sig")
            expected_claude = (ROOT / "CLAUDE.md").read_text(encoding="utf-8-sig")
            self.assertEqual(expected_claude.strip(), claude.strip(), "初始化生成的 CLAUDE.md 必须与 canonical 模板一致")
            agents = (workspace / "AGENTS.md").read_text(encoding="utf-8-sig")
            expected_agents = (ROOT / "AGENTS.md").read_text(encoding="utf-8-sig")
            self.assertEqual(expected_agents.strip(), agents.strip(), "初始化生成的 AGENTS.md 必须与 canonical 模板一致")
            cursor = (workspace / ".cursor/rules/instructions.mdc").read_text(encoding="utf-8-sig")
            expected_cursor = (ROOT / ".cursor/rules/instructions.mdc").read_text(encoding="utf-8-sig")
            self.assertEqual(expected_cursor.strip(), cursor.strip(), "初始化生成的 Cursor 全局规则必须与标准模板一致")
            for role in ("developer", "quality-architect", "qa-engineer", "sdet"):
                generated_role = (workspace / f".cursor/rules/{role}.mdc").read_text(encoding="utf-8-sig")
                expected_role = (ROOT / f".cursor/rules/{role}.mdc").read_text(encoding="utf-8-sig")
                self.assertEqual(expected_role.strip(), generated_role.strip(), f"Cursor 角色模板不一致: {role}")

            before = {
                str(path.relative_to(workspace)): path.read_bytes()
                for path in workspace.rglob("*")
                if path.is_file() and path.name != script_name
            }
            second = subprocess.run(command, capture_output=True, text=True, encoding="utf-8", errors="replace", check=False, timeout=60)
            self.assertEqual(0, second.returncode, second.stdout + second.stderr)
            after = {
                str(path.relative_to(workspace)): path.read_bytes()
                for path in workspace.rglob("*")
                if path.is_file() and path.name != script_name
            }
            self.assertEqual(before, after, "重复初始化必须保持幂等，不得重复追加规则")

    def test_bash_initializer_offline_and_idempotent(self):
        bash = shutil.which("bash")
        self.assertIsNotNone(bash, "需要 Bash 才能执行初始化端到端测试")
        self.run_initializer("init-project.sh", [bash])

    def test_powershell_initializer_offline_and_idempotent(self):
        powershell = shutil.which("powershell.exe") or shutil.which("pwsh")
        self.assertIsNotNone(powershell, "需要 PowerShell 才能执行初始化端到端测试")
        self.run_initializer("init-project.ps1", [powershell, "-NoProfile", "-File"])


if __name__ == "__main__":
    unittest.main()
