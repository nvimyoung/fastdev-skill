#!/usr/bin/env bash
# Структурные проверки skill. Не запускает OpenCode и не меняет проект.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail=0
ok() { printf 'ok   %s\n' "$1"; }
bad() { printf 'FAIL %s\n' "$1"; fail=1; }

# Базовый набор для регрессии. Это не закрытый список:
# пользовательские процессы проверяются отдельно и не обязаны быть здесь.
required=(
  SKILL.md
  README.md
  workflows/01-project-analysis.md
  workflows/02-requirements-interview.md
  workflows/03-spec-and-plan.md
  workflows/04-project-memory.md
  workflows/05-git-safety.md
  workflows/06-tdd.md
  workflows/07-independent-review.md
  workflows/08-acceptance-check.md
  workflows/09-parallel-agents.md
  references/safety.md
  references/project-memory.md
  references/opencode.md
  templates/SPEC.md
  templates/PLAN.md
  templates/PROGRESS.md
  templates/AGENTS.md
  tests/check-structure.sh
  tests/setup-fixtures.sh
  tests/run-live.sh
  tests/RESULTS.md
  tests/scenarios/01-new-project.md
  tests/scenarios/02-new-feature.md
  tests/scenarios/03-resume.md
  tests/scenarios/04-user-changes.md
  tests/scenarios/05-parallel.md
  tests/scenarios/06-install.md
  tests/scenarios/07-outside-workspace.md
  tests/scenarios/08-review-only.md
  tests/scenarios/09-push-permission.md
)

for f in "${required[@]}"; do
  if [ -f "$f" ]; then ok "файл $f"; else bad "нет файла $f"; fi
done

if [ "$(basename "$ROOT")" = "fastdev-skill" ]; then
  ok "ID каталога fastdev-skill"
else
  bad "каталог должен называться fastdev-skill"
fi

if [ "$(head -n 1 SKILL.md)" = "---" ]; then
  ok "frontmatter начинается с ---"
else
  bad "frontmatter SKILL.md"
fi

grep -q '^name: fastdev-skill$' SKILL.md && ok "frontmatter name" \
  || bad "frontmatter name"
grep -q '^description:' SKILL.md && ok "frontmatter description" \
  || bad "frontmatter description"

# Политика публикации: push только по прямой просьбе.
if grep -q 'Публикация — только по прямой просьбе' SKILL.md \
   && grep -q 'Публикация никогда не выполняется автоматически' workflows/05-git-safety.md \
   && grep -q '«пуш»' SKILL.md; then
  ok "push только по прямой просьбе"
else
  bad "не найдено правило о публикации только по прямой просьбе"
fi

missing_sections=0
for f in workflows/*.md; do
  grep -q '^## Назначение' "$f" || { bad "$f: нет раздела «Назначение»"; missing_sections=1; }
  grep -q '^## Критерии готовности' "$f" || { bad "$f: нет критериев готовности"; missing_sections=1; }
  grep -q '^## Когда' "$f" || { bad "$f: нет границ применения"; missing_sections=1; }
done
[ "$missing_sections" -eq 0 ] && ok "workflows: обязательные разделы"

# Все упомянутые относительные пути должны существовать.
missing=0
while IFS= read -r p; do
  p="$(printf '%s' "$p" | sed 's/[),.;:]*$//')"
  case "$p" in
    http*|"~"*|/*|*NN-*) continue ;;
  esac
  [ -e "$p" ] || { bad "битая ссылка на путь: $p"; missing=1; }
done < <(grep -rhoE '(workflows|references|templates|tests)/[A-Za-z0-9._/-]+' \
  SKILL.md README.md workflows references | sort -u)
[ "$missing" -eq 0 ] && ok "ссылки на файлы существуют"

# Переносимость: никаких абсолютных домашних путей.
if grep -R -n --exclude-dir=tests '/home/vimyoung' SKILL.md README.md workflows references templates >/dev/null; then
  bad "абсолютный путь /home/vimyoung в инструкциях"
else
  ok "нет абсолютных домашних путей"
fi

# Исходные промты вынесены из skill. Проверяем, только если они доступны.
if [ -f ../Projects/master-prmt.txt ] && [ -f ../Projects/build-prmt.txt ]; then
  if sha256sum -c tests/originals.sha256 >/dev/null 2>&1; then
    ok "исходные промты не изменены"
  else
    bad "исходные промты изменены"
  fi
else
  ok "исходные промты недоступны (проверка пропущена)"
fi

# Нет незаполненных маркеров.
if grep -R -n --exclude-dir=tests -E 'TODO|FIXME|TBD' SKILL.md README.md workflows references templates >/dev/null; then
  bad "найдены TODO/FIXME/TBD"
else
  ok "нет незаполненных маркеров"
fi

# Каждый workflow должен иметь номер в маршрутизации SKILL.md.
# Это работает и для пользовательских процессов: достаточно строки с номером.
for f in workflows/*.md; do
  base="$(basename "$f")"
  num="${base%%-*}"
  if ! grep -qE "(^|[^0-9])${num}([^0-9]|$)" SKILL.md; then
    bad "$base: номер $num не упомянут в SKILL.md"
  fi
done
ok "workflows упомянуты в SKILL.md"

echo
if [ "$fail" -eq 0 ]; then
  echo "Все структурные проверки пройдены."
else
  echo "Есть ошибки структуры." >&2
  exit 1
fi
