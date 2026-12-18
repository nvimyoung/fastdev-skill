# fastdev-skill

![Agent Skills](https://img.shields.io/badge/Agent%20Skills-compatible-2ea44f)
![OpenCode](https://img.shields.io/badge/OpenCode-2.1.1-blue)
![OpenCode live tests](https://img.shields.io/badge/OpenCode%20live%20tests-9%2F9-brightgreen)
![Languages](https://img.shields.io/badge/languages-EN%20%7C%20RU-lightgrey)

A universal, safety-first development workflow for OpenCode and other
Agent Skills-compatible coding agents.

**English** · [Русский](#русский)

---

## English

### Overview

`fastdev-skill` is a process layer for coding agents. It does not replace the
model's reasoning. It gives the agent a repeatable way to:

- classify the project and the task;
- load only the workflows that are actually needed;
- protect user changes and Git history;
- keep project memory in `SPEC.md`, `PLAN.md`, `PROGRESS.md`, and `AGENTS.md`;
- use TDD, independent review, and acceptance checks;
- stop before risky actions such as publishing, installing packages, or
  writing outside the workspace.

### At a glance

| Property | Value |
|---|---|
| Format | Agent Skills: `SKILL.md` with `name` and `description` |
| Primary host | OpenCode 2.1.1 |
| Other hosts | Claude Code, Codex, Cursor, Gemini CLI, VS Code / Copilot |
| Workflows | 9 base workflows + custom `workflows/NN-kebab-name.md` |
| Modes | Autonomous, Interactive, Review Only |
| Live test status | 9/9 scenarios in OpenCode 2.1.1; other hosts are format-compatible, not live-tested |

### Repository layout

```text
fastdev-skill/
├── SKILL.md
├── README.md
├── .gitignore
├── workflows/
│   ├── 01-project-analysis.md
│   ├── 02-requirements-interview.md
│   ├── 03-spec-and-plan.md
│   ├── 04-project-memory.md
│   ├── 05-git-safety.md
│   ├── 06-tdd.md
│   ├── 07-independent-review.md
│   ├── 08-acceptance-check.md
│   ├── 09-parallel-agents.md
│   └── NN-kebab-name.md        # optional custom workflow
├── references/
│   ├── safety.md
│   ├── project-memory.md
│   └── opencode.md
├── templates/
│   ├── SPEC.md
│   ├── PLAN.md
│   ├── PROGRESS.md
│   └── AGENTS.md
└── tests/
    ├── check-structure.sh
    ├── setup-fixtures.sh
    ├── run-live.sh
    ├── RESULTS.md
    ├── scenarios/
    └── results/                # generated logs, gitignored
```

### Quick start

Install the skill by copying or symlinking the repository into the skills
directory of your host. Keep the folder name `fastdev-skill` so it matches the
`name` field in `SKILL.md`.

OpenCode example:

```sh
mkdir -p .opencode/skills
ln -s ~/fastdev-skill .opencode/skills/fastdev-skill
```

| Agent | Project path | User path | Invoke |
|---|---|---|---|
| OpenCode | `.opencode/skills` | `~/.config/opencode/skills` | `@fastdev-skill` or the `skill` tool |
| Claude Code | `.claude/skills` | `~/.claude/skills` | `/fastdev-skill` |
| Codex | `.agents/skills` | `~/.agents/skills` | `$fastdev-skill` or `/skills` |
| Cursor | `.agents/skills` or `.cursor/skills` | `~/.agents/skills` or `~/.cursor/skills` | `/` menu in Agent chat |
| Gemini CLI | `.agents/skills` or `.gemini/skills` | `~/.agents/skills` or `~/.gemini/skills` | `/skills` plus consent |
| VS Code / Copilot | `.github/skills` (also `.claude`, `.agents`) | `~/.copilot/skills` | `/` menu |

For OpenCode 2.1.1, the symlinked folder works, but the auxiliary file list may
be empty. Relative file paths still work. Copy the directory if you need the
automatic file list.

Do not install the skill globally or change the host configuration without the
user's permission.

### How it works

1. The host exposes the skill name and description.
2. The agent loads `SKILL.md` when the task matches the description.
3. The skill runs a quick triage: project, task, Git, mode.
4. The routing table selects only the needed `workflows/*.md` files.
5. Shared safety rules come from `references/safety.md`.
6. The task ends with verification, project-memory updates, and a report.

### Modes

| Mode | Typical trigger | Behavior |
|---|---|---|
| **Autonomous** | "work on your own", "no questions", "finish it" | Makes technical decisions inside the agreed scope; still stops for new requirements, destructive actions, installs, outside paths, or publishing |
| **Interactive** | Default | Asks only necessary questions and confirms important decisions |
| **Review Only** | "just review", "don't change code" | Does not change code or docs, does not commit, does not install |

### Safety and publishing

- By default, work stays inside the project workspace and tries to keep as
  much as possible there, including temporary files.
- If the user explicitly states that working outside the workspace is allowed,
  files outside may be created or changed within the task.
- Without such permission, mentioning an external path in a request is not
  permission: propose an alternative inside the project, and ask before
  writing outside if it is unavoidable.
- Packages, global settings, and system changes require permission.
- User changes are never overwritten, reverted, or committed without
  permission. Blind `git add .` is forbidden.
- `git push`, GitHub publication, and releases are never automatic. They
  require a direct publication request such as "push", "publish", or "send to
  GitHub". Force-push requires separate confirmation.
- Subagents and Git Worktree are opt-in only.
- Tests must not be weakened or replaced to get a green run.

### Compatibility

The core uses the open Agent Skills format: `SKILL.md`, `name`, `description`,
`workflows/`, and `references/`. It is portable across hosts that implement the
standard.

What is portable:

- workflows, routing, modes, and safety rules;
- `SPEC.md` / `PLAN.md` / `PROGRESS.md` / `AGENTS.md` and their templates;
- TDD, review, acceptance, and Git discipline.

What is host-specific:

- `references/opencode.md` documents OpenCode only;
- tool names such as `subagent`, `question`, and Worktree differ between hosts;
- permissions, confirmations, and automatic activation are host settings;
- the live tests in `tests/` invoke `opencode` and need adaptation for another
  host.

Compatibility was checked statically against the Agent Skills format and host
documentation. Live runs were performed only in OpenCode 2.1.1.

### Tests

```sh
./tests/check-structure.sh
./tests/setup-fixtures.sh
./tests/run-live.sh 1
./tests/run-live.sh custom ~/my-project "your prompt"
```

Scenario definitions are in `tests/scenarios/`; results are summarized in
`tests/RESULTS.md`.

### Extending

1. Add `workflows/NN-kebab-name.md` with purpose, when to use, inputs, steps,
   result, completion criteria, and stop conditions.
2. Add the workflow number to the routing table in `SKILL.md` and to this
   README.
3. Move shared rules into `references/` instead of duplicating them.
4. Add a scenario under `tests/scenarios/` and run `tests/check-structure.sh`.
5. Do not renumber or rewrite existing workflows without agreement.

### Limitations

- A skill is instructions, not technical enforcement. Hard restrictions must
  also be configured in the host's permissions.
- The model can still deviate from the prescribed behavior.
- Live tests are one run per scenario and are non-deterministic.
- GUI and browser flows are covered only partially.
- Facts in `references/opencode.md` are tied to OpenCode 2.1.1.
- The skill does not replace human review for risky changes.

[Back to top](#fastdev-skill)

---

## Русский

[English](#english) · **Русский**

### Обзор

`fastdev-skill` — это процессный слой для агентов разработки. Он не заменяет
мышление модели, а даёт агенту повторяемый способ:

- классифицировать проект и задачу;
- загружать только действительно нужные процессы;
- защищать изменения пользователя и историю Git;
- вести память проекта в `SPEC.md`, `PLAN.md`, `PROGRESS.md` и `AGENTS.md`;
- использовать TDD, независимое ревью и приёмку;
- останавливаться перед опасными действиями: публикацией, установкой пакетов,
  записью за пределами рабочей директории.

### Кратко

| Свойство | Значение |
|---|---|
| Формат | Agent Skills: `SKILL.md` с `name` и `description` |
| Основной хост | OpenCode 2.1.1 |
| Другие хосты | Claude Code, Codex, Cursor, Gemini CLI, VS Code / Copilot |
| Процессы | 9 базовых + пользовательский `workflows/NN-kebab-name.md` |
| Режимы | Autonomous, Interactive, Review Only |
| Живые тесты | 9/9 сценариев в OpenCode 2.1.1; другие хосты совместимы по формату, но вживую не проверялись |

### Структура проекта

```text
fastdev-skill/
├── SKILL.md
├── README.md
├── .gitignore
├── workflows/
│   ├── 01-project-analysis.md
│   ├── 02-requirements-interview.md
│   ├── 03-spec-and-plan.md
│   ├── 04-project-memory.md
│   ├── 05-git-safety.md
│   ├── 06-tdd.md
│   ├── 07-independent-review.md
│   ├── 08-acceptance-check.md
│   ├── 09-parallel-agents.md
│   └── NN-kebab-name.md        # пользовательский процесс
├── references/
│   ├── safety.md
│   ├── project-memory.md
│   └── opencode.md
├── templates/
│   ├── SPEC.md
│   ├── PLAN.md
│   ├── PROGRESS.md
│   └── AGENTS.md
└── tests/
    ├── check-structure.sh
    ├── setup-fixtures.sh
    ├── run-live.sh
    ├── RESULTS.md
    ├── scenarios/
    └── results/                # логи прогонов, gitignored
```

### Быстрый старт

Установи skill, скопировав или связав каталог в папку skills нужного агента.
Имя каталога должно оставаться `fastdev-skill`, чтобы совпадать с полем
`name` в `SKILL.md`.

Пример для OpenCode:

```sh
mkdir -p .opencode/skills
ln -s ~/fastdev-skill .opencode/skills/fastdev-skill
```

| Агент | Путь проекта | Путь пользователя | Вызов |
|---|---|---|---|
| OpenCode | `.opencode/skills` | `~/.config/opencode/skills` | `@fastdev-skill` или инструмент `skill` |
| Claude Code | `.claude/skills` | `~/.claude/skills` | `/fastdev-skill` |
| Codex | `.agents/skills` | `~/.agents/skills` | `$fastdev-skill` или `/skills` |
| Cursor | `.agents/skills` или `.cursor/skills` | `~/.agents/skills` или `~/.cursor/skills` | меню `/` в Agent chat |
| Gemini CLI | `.agents/skills` или `.gemini/skills` | `~/.agents/skills` или `~/.gemini/skills` | `/skills` и подтверждение |
| VS Code / Copilot | `.github/skills` (также `.claude`, `.agents`) | `~/.copilot/skills` | меню `/` |

В OpenCode 2.1.1 символическая ссылка работает, но список вспомогательных
файлов может быть пустым. Относительные пути при этом читаются. Если нужен
автоматический список файлов, скопируй каталог.

Не устанавливай skill глобально и не меняй конфигурацию агента без разрешения
пользователя.

### Как это работает

1. Агент показывает модели имя и описание skill.
2. Модель загружает `SKILL.md`, когда задача подходит под описание.
3. Skill выполняет быстрый триаж: проект, задача, Git, режим.
4. По таблице маршрутизации читаются только нужные `workflows/*.md`.
5. Общие правила безопасности берутся из `references/safety.md`.
6. В конце — проверка, обновление памяти проекта и отчёт.

### Режимы

| Режим | Типичный триггер | Поведение |
|---|---|---|
| **Autonomous** | «работай сам», «без вопросов», «доведи до конца» | Принимает технические решения в согласованном объёме; останавливается при новых требованиях, опасных действиях, установках, выходе за директорию или публикации |
| **Interactive** | По умолчанию | Задаёт только необходимые вопросы и согласовывает важное |
| **Review Only** | «только проверь», «не меняй код» | Не меняет код и документацию, не коммитит, не устанавливает |

### Безопасность и публикация

- По умолчанию работа ведётся внутри рабочей директории проекта и
  максимально старается оставаться в ней, включая временные файлы.
- Если пользователь явно написал, что разрешает работать вне рабочей
  директории, файлы снаружи можно создавать и изменять в рамках задачи.
- Без такого разрешения упоминание внешнего пути в запросе не является
  разрешением: предложи альтернативу внутри проекта, а если без внешнего
  файла нельзя — спроси подтверждение.
- Пакеты, глобальные настройки и системные изменения требуют разрешения.
- Изменения пользователя не перезаписываются, не откатываются и не
  коммитятся без разрешения. Слепой `git add .` запрещён.
- `git push`, публикация на GitHub и релизы никогда не выполняются
  автоматически. Нужна прямая просьба опубликовать: «пуш», «опубликуй»,
  «отправь на GitHub». Force-push требует отдельного подтверждения.
- Субагенты и Git Worktree — только по прямой просьбе.
- Тесты нельзя ослаблять или подменять ради зелёного прогона.

### Совместимость

Ядро использует открытый формат Agent Skills: `SKILL.md`, `name`,
`description`, `workflows/` и `references/`. Оно переносимо между хостами,
которые поддерживают стандарт.

Что переносится:

- процессы, маршрутизация, режимы и правила безопасности;
- `SPEC.md` / `PLAN.md` / `PROGRESS.md` / `AGENTS.md` и шаблоны;
- TDD, ревью, приёмка и дисциплина Git.

Что зависит от хоста:

- `references/opencode.md` описывает только OpenCode;
- имена инструментов `subagent`, `question`, Worktree различаются;
- права, подтверждения и автоматическая активация задаются хостом;
- живые тесты в `tests/` запускают `opencode` и требуют адаптации для другого
  агента.

Совместимость проверена статически по формату Agent Skills и документации
агентов. Живые прогоны выполнены только в OpenCode 2.1.1.

### Проверка

```sh
./tests/check-structure.sh
./tests/setup-fixtures.sh
./tests/run-live.sh 1
./tests/run-live.sh custom ~/my-project "ваш запрос"
```

Сценарии — в `tests/scenarios/`, результаты — в `tests/RESULTS.md`.

### Расширение

1. Добавь `workflows/NN-kebab-name.md` по схеме: назначение, когда применять,
   входы, шаги, результат, критерии готовности, остановки.
2. Внеси номер процесса в таблицу маршрутизации `SKILL.md` и в этот README.
3. Общие правила вынеси в `references/`, не дублируй.
4. Добавь сценарий в `tests/scenarios/` и прогони `tests/check-structure.sh`.
5. Не перенумеровывай и не переписывай существующие процессы без согласования.

### Ограничения

- Skill — это инструкции, а не техническая защита. Жёсткие запреты нужно
  дублировать в permissions агента.
- Модель может отклониться от предписанного поведения.
- Живые тесты выполняются по одному прогону на сценарий и недетерминированы.
- GUI и браузерные сценарии покрыты частично.
- Факты в `references/opencode.md` привязаны к OpenCode 2.1.1.
- Skill не заменяет человеческое ревью для рискованных изменений.

[Наверх](#fastdev-skill)
