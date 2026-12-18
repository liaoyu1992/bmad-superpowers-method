from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
INIT_SCRIPTS = (ROOT / "init-project.ps1", ROOT / "init-project.sh")


class WorkflowTemplateTests(unittest.TestCase):
    def test_current_learning_index_has_no_missing_entries(self):
        index = (ROOT / "docs/learning/LEARNING.md").read_text(encoding="utf-8-sig")
        references = re.findall(r"entries/[a-zA-Z0-9._-]+\.md", index)
        missing = [ref for ref in references if not (ROOT / "docs/learning" / ref).is_file()]
        self.assertEqual([], missing, f"经验索引存在悬空引用: {missing}")

    def test_init_scripts_start_with_empty_learning_index(self):
        for script in INIT_SCRIPTS:
            with self.subTest(script=script.name):
                content = script.read_text(encoding="utf-8-sig")
                self.assertNotRegex(content, r"\| L-\d+ \|[^\n]*entries/")
                self.assertIn("<!-- 新经验在此行下方追加 -->", content)
                self.assertIn("索引中的文件路径必须存在", content)

    def test_init_scripts_include_executable_project_context(self):
        required_sections = (
            "## 仓库与交付边界",
            "## 工具链与验证命令",
            "## 架构调用链与隐式契约",
            "## 复用资产与标杆实现",
            "## 本机配置与执行边界",
            "## 验证基线与人工验证",
        )
        for script in INIT_SCRIPTS:
            with self.subTest(script=script.name):
                content = script.read_text(encoding="utf-8-sig")
                for section in required_sections:
                    self.assertIn(section, content)

    def test_quality_rules_require_evidence_and_explicit_not_run_status(self):
        quality = (ROOT / ".skills/quality-gate/SKILL.md").read_text(encoding="utf-8-sig")
        test_skill = (ROOT / ".skills/test/SKILL.md").read_text(encoding="utf-8-sig")
        for content in (quality, test_skill):
            self.assertIn("NOT_RUN", content)
            self.assertIn("BLOCKED", content)
            self.assertIn("退出码", content)
        self.assertIn("存量失败", quality)
        self.assertIn("MANUAL", test_skill)
    def test_workflow_contains_distilled_engineering_rules(self):
        workflow = (ROOT / "DEVELOPMENT_WORKFLOW.md").read_text(encoding="utf-8-sig")
        for phrase in (
            "真理来源分域",
            "先勘察、再复用、后计划",
            "N 方对齐",
            "NOT_RUN",
            "MANUAL",
            "经验晋升",
        ):
            self.assertIn(phrase, workflow)

    def test_entry_skills_enforce_design_baseline_and_bounded_learning(self):
        designer = (ROOT / ".skills/designer/SKILL.md").read_text(encoding="utf-8-sig")
        architect = (ROOT / ".skills/architect/SKILL.md").read_text(encoding="utf-8-sig")
        boss = (ROOT / ".skills/SKILL.md").read_text(encoding="utf-8-sig")
        self.assertIn("步骤 0：确认设计基准与裁剪", designer)
        self.assertIn("事实来源", architect)
        self.assertIn("最多 5 条", boss)
    def test_init_scripts_include_validator_and_require_project_context(self):
        for script in INIT_SCRIPTS:
            with self.subTest(script=script.name):
                content = script.read_text(encoding="utf-8-sig")
                self.assertIn(".skills/quality-gate/scripts", content)
                self.assertIn("整个 .skills/ 目录", content)
                self.assertNotIn("（可选）编辑 .claude/project-context.md", content)

    def test_all_skills_use_governed_learning(self):
        for skill in (ROOT / ".skills").glob("**/SKILL.md"):
            with self.subTest(skill=skill.relative_to(ROOT)):
                content = skill.read_text(encoding="utf-8-sig")
                self.assertNotIn("如有新经验", content)
                self.assertNotIn("任务结束后将新经验写回", content)
                if "与经验库联动" in content:
                    self.assertIn("learning-mechanism.md", content)

    def test_cross_ide_entry_rules_stay_consistent(self):
        targets = (
            ROOT / ".cursor/rules/instructions.mdc",
            *INIT_SCRIPTS,
        )
        for target in targets:
            with self.subTest(target=target.name):
                content = target.read_text(encoding="utf-8-sig")
                self.assertIn("Spec 管目标", content)
                self.assertIn("AUTO 或 MANUAL", content)
                self.assertIn("最多 5 条", content)

    def test_implementation_and_repair_skills_use_current_project_evidence(self):
        for name in ("backend", "frontend"):
            content = (ROOT / f".skills/{name}/SKILL.md").read_text(encoding="utf-8-sig")
            self.assertIn("标杆实现", content)
            self.assertIn("真实退出码", content)
        loop = (ROOT / ".skills/loop/SKILL.md").read_text(encoding="utf-8-sig")
        self.assertIn("BLOCKED", loop)
        self.assertIn("NOT_RUN", loop)

    def test_init_project_context_matches_canonical_template(self):
        expected = (ROOT / ".claude/project-context.md").read_text(encoding="utf-8-sig").strip()
        patterns = (
            r"@'\r?\n(# 项目上下文.*?)\r?\n'@ \| Out-File -FilePath \$projectContextPath",
            r"cat > \"\$PC_FILE\" <<'EOF'\r?\n(# 项目上下文.*?)\r?\nEOF",
        )
        for script, pattern in zip(INIT_SCRIPTS, patterns):
            with self.subTest(script=script.name):
                content = script.read_text(encoding="utf-8-sig")
                match = re.search(pattern, content, re.S)
                self.assertIsNotNone(match)
                self.assertEqual(expected, match.group(1).strip())

    def test_upgrade_guide_and_domain_practices_are_linked(self):
        upgrade = (ROOT / "UPGRADE.md").read_text(encoding="utf-8-sig")
        self.assertIn("非破坏", upgrade)
        self.assertIn("不得覆盖", upgrade)
        self.assertIn("workflow_check.py all", upgrade)
        practices = (ROOT / ".skills/references/domain-and-state-invariants.md").read_text(encoding="utf-8-sig")
        for phrase in ("业务语义与不变量", "缓存与状态生命周期", "幂等、确认、取消与重试", "可观察降级与空状态"):
            self.assertIn(phrase, practices)
        for skill in ("architect", "planner", "test", "quality-gate"):
            content = (ROOT / f".skills/{skill}/SKILL.md").read_text(encoding="utf-8-sig")
            self.assertIn("domain-and-state-invariants.md", content)

    def test_distilled_assets_do_not_embed_private_environment_literals(self):
        relative_files = (
            "DEVELOPMENT_WORKFLOW.md",
            "UPGRADE.md",
            "README.md",
            "CLAUDE.md",
            "AGENTS.md",
            "init-project.ps1",
            "init-project.sh",
            ".claude/project-context.md",
            ".claude/instructions.md",
            ".skills/SKILL.md",
            ".skills/planner/SKILL.md",
            ".skills/designer/SKILL.md",
            ".skills/architect/SKILL.md",
            ".skills/requirement/SKILL.md",
            ".skills/grill/SKILL.md",
            ".skills/test/SKILL.md",
            ".skills/quality-gate/SKILL.md",
            ".skills/alignment/SKILL.md",
            ".skills/references/engineering-practices.md",
            ".skills/references/verification-evidence.md",
            ".skills/references/learning-mechanism.md",
            ".skills/references/domain-and-state-invariants.md",
            "docs/learning/entries/tdd-common-pitfalls.md",
            "docs/learning/entries/api-contract-checklist.md",
            "docs/learning/entries/null-safety-patterns.md",
        )
        forbidden_patterns = (
            r"(?:[0-9]{1,3}\.){3}[0-9]{1,3}",
            r"BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY",
            r"[a-zA-Z]+://[^\s/]+:[^\s/@]+@",
            r"[a-zA-Z]:[\\/]Users[\\/]",
        )
        for relative_file in relative_files:
            with self.subTest(file=relative_file):
                content = (ROOT / relative_file).read_text(encoding="utf-8-sig")
                for pattern in forbidden_patterns:
                    self.assertNotRegex(content, pattern)


if __name__ == "__main__":
    unittest.main()
