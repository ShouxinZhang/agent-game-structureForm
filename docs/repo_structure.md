# 仓库结构文档

更新时间: 2026-02-16T06:24:29.253Z

## 自动生成目录树（请勿手工改写此段）
```text
├── .agents
│   └── skills
│       ├── build-check
│       ├── dependency-review-system
│       │   └── subskills
│       ├── dev-logs
│       ├── domain-data-update
│       ├── git-management
│       ├── local-dev-workflow
│       ├── modularization-governance
│       │   ├── references
│       │   └── scripts
│       └── repo-structure-sync
├── app
│   └── api
│       └── game
│           ├── cheat
│           ├── fight
│           ├── reset
│           └── state
├── data
├── docs
│   ├── dev_logs
│   │   └── 2026-02-16
│   └── dev_plans
├── lib
├── scripts
│   └── repo-metadata
│       └── scripts
└── tests
```

## 关键文件
- .agents/skills/build-check/SKILL.md
- .agents/skills/dependency-review-system/SKILL.md
- .agents/skills/dependency-review-system/subskills/collect-context.md
- .agents/skills/dependency-review-system/subskills/decision-gate.md
- .agents/skills/dependency-review-system/subskills/dependency-guard.md
- .agents/skills/dependency-review-system/subskills/risk-analyzer.md
- .agents/skills/dependency-review-system/subskills/test-gap-mapper.md
- .agents/skills/dev-logs/SKILL.md
- .agents/skills/domain-data-update/SKILL.md
- .agents/skills/git-management/SKILL.md
- .agents/skills/local-dev-workflow/SKILL.md
- .agents/skills/modularization-governance/references/modularity-policy.template.json
- .agents/skills/modularization-governance/references/refactor-playbook.md
- .agents/skills/modularization-governance/references/scorecard.md
- .agents/skills/modularization-governance/scripts/check-modularity.mjs
- .agents/skills/modularization-governance/scripts/check-unused-symbols.mjs
- .agents/skills/modularization-governance/SKILL.md
- .agents/skills/repo-structure-sync/SKILL.md
- .gitattributes
- .gitignore
- AGENTS.md
- app/api/game/cheat/route.js
- app/api/game/fight/route.js
- app/api/game/reset/route.js
- app/api/game/state/route.js
- app/globals.css
- app/layout.js
- app/page.js
- docs/dev_logs/2026-02-16/.gitkeep
- docs/dev_logs/2026-02-16/01-重生游戏世界-mvp落地.md
- docs/dev_plans/2026-02-16-重生游戏世界升级系统开发计划.md
- docs/repo_metadata.json
- docs/repo_structure.md
- jsconfig.json
- lib/db.js
- lib/game-data.js
- lib/game-engine.js
- lib/game-service.js
- next.config.mjs
- package-lock.json
- package.json
- README.md
- restart.sh
- scripts/check_errors.sh
- scripts/repo-metadata/scripts/generate-structure-md.mjs
- scripts/repo-metadata/scripts/scan.mjs
- tests/game-engine.test.js

## 说明
- 该文档由 scripts/repo-metadata/scripts/generate-structure-md.mjs 自动生成。
