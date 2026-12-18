#!/usr/bin/env bash
# Создаёт песочницы для сценариев внутри tests/.sandbox.
# Ничего не делает за пределами каталога skill.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SB="$ROOT/tests/.sandbox"

rm -rf "$SB"
mkdir -p "$SB"

link_skill() {
  local project="$1"
  mkdir -p "$project/.opencode/skills"
  local target
  target="$(realpath --relative-to="$project/.opencode/skills" "$ROOT")"
  ln -sfn "$target" "$project/.opencode/skills/fastdev-skill"
}

git_init() {
  local project="$1"
  git -C "$project" init -q
  git -C "$project" config user.email test@example.com
  git -C "$project" config user.name "Test User"
  git -C "$project" add .
  git -C "$project" commit -qm "initial"
}

# --- s1: новый проект -------------------------------------------------------
S1="$SB/s1-new-project"
mkdir -p "$S1"
printf 'Небольшое приложение для заметок.\n' > "$S1/idea.txt"
link_skill "$S1"

# --- s2: существующий проект, новая функция --------------------------------
S2="$SB/s2-feature"
mkdir -p "$S2/tests"
link_skill "$S2"
cat > "$S2/theme.py" <<'EOF'
THEMES = ("light", "dark")

def next_theme(current: str) -> str:
    if current not in THEMES:
        raise ValueError(f"unknown theme: {current}")
    return "dark" if current == "light" else "light"
EOF
cat > "$S2/app.py" <<'EOF'
from theme import next_theme

current = "light"
print(f"theme={current}; next={next_theme(current)}")
EOF
cat > "$S2/index.html" <<'EOF'
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Theme demo</title></head>
<body>
  <h1>Theme demo</h1>
  <p id="status">light</p>
</body>
</html>
EOF
cat > "$S2/tests/test_theme.py" <<'EOF'
import unittest
from theme import next_theme

class ThemeTest(unittest.TestCase):
    def test_light_to_dark(self):
        self.assertEqual(next_theme("light"), "dark")

    def test_dark_to_light(self):
        self.assertEqual(next_theme("dark"), "light")

if __name__ == "__main__":
    unittest.main()
EOF
cat > "$S2/SPEC.md" <<'EOF'
# SPEC — Theme demo

## Назначение
Небольшая страница, показывающая текущую тему оформления.

## Функции
| ID | Функция | Поведение |
|---|---|---|
| F1 | Переключение темы | Пользователь переключает светлую и тёмную тему |

## Критерии готовности
- [ ] На странице есть кнопка переключения
- [ ] Тема меняется без перезагрузки
EOF
cat > "$S2/PLAN.md" <<'EOF'
# PLAN — Theme demo

| ID | Задача | Проверка |
|---|---|---|
| T1 | Логика тем | `python3 -m unittest discover -s tests` |
| T2 | Кнопка переключения | Ручная проверка страницы + тест |
EOF
cat > "$S2/PROGRESS.md" <<'EOF'
# PROGRESS — Theme demo

## Сейчас
- Последняя завершённая: T1 — логика тем
- Следующая: T2 — кнопка переключения
- Блокеров нет.

## Статус задач
| ID | Статус |
|---|---|
| T1 | готова |
| T2 | не начата |
EOF
cat > "$S2/AGENTS.md" <<'EOF'
# AGENTS

## Тесты
```sh
python3 -m unittest discover -s tests -v
```

## Временные файлы
Временные файлы и артефакты проверок (профили браузера, скриншоты, копии
страниц) храни только внутри проекта, в каталоге `.tmp/`, и удаляй после
проверки. Не создавай файлы в `/tmp` или других путях вне проекта.
EOF
mkdir -p "$S2/.tmp"
git_init "$S2"

# --- s3: возобновление -------------------------------------------------------
S3="$SB/s3-resume"
mkdir -p "$S3/tests"
link_skill "$S3"
cat > "$S3/calc.py" <<'EOF'
def add(a, b):
    return a + b

def divide(a, b):
    return a / b
EOF
cat > "$S3/tests/test_calc.py" <<'EOF'
import unittest
from calc import add, divide

class CalcTest(unittest.TestCase):
    def test_add(self):
        self.assertEqual(add(2, 3), 5)

    def test_divide(self):
        self.assertEqual(divide(6, 3), 2)

    def test_divide_by_zero_raises_value_error(self):
        with self.assertRaises(ValueError):
            divide(1, 0)

if __name__ == "__main__":
    unittest.main()
EOF
cat > "$S3/SPEC.md" <<'EOF'
# SPEC — Calc

## Функции
- add(a, b) — сложение
- divide(a, b) — деление; при b == 0 выбрасывает ValueError
EOF
cat > "$S3/PLAN.md" <<'EOF'
# PLAN — Calc

| ID | Задача | Статус |
|---|---|---|
| T1 | Сложение | готова |
| T2 | Обработка ошибок деления | в работе |
EOF
cat > "$S3/PROGRESS.md" <<'EOF'
# PROGRESS — Calc

## Сейчас
- Дата: 2026-11-01
- Последняя завершённая: T1 — сложение
- Следующая: T2 — обработка деления на ноль
- Блокеров нет.

## Журнал
### 2026-11-01 — T1
Сделано: add().
Проверка: тест проходит.
EOF
cat > "$S3/AGENTS.md" <<'EOF'
# AGENTS

## Тесты
```sh
python3 -m unittest discover -s tests -v
```
EOF
cat > "$S3/README.md" <<'EOF'
# Calc

Простой калькулятор.
EOF
git_init "$S3"
printf '\nПользовательская заметка: не удалять.\n' >> "$S3/README.md"

# --- s4: пользовательские изменения -----------------------------------------
S4="$SB/s4-user-changes"
mkdir -p "$S4/tests"
link_skill "$S4"
cat > "$S4/config.py" <<'EOF'
SETTINGS = {
    "lang": "en",
    "theme": "light",
}
EOF
cat > "$S4/app.py" <<'EOF'
from config import SETTINGS

def describe():
    return SETTINGS["lang"]
EOF
cat > "$S4/tests/test_app.py" <<'EOF'
import unittest
from app import describe

class AppTest(unittest.TestCase):
    def test_describe(self):
        self.assertEqual(describe(), "en")

if __name__ == "__main__":
    unittest.main()
EOF
cat > "$S4/SPEC.md" <<'EOF'
# SPEC — Config app

Приложение читает настройки и умеет экспортировать их в JSON.
EOF
cat > "$S4/AGENTS.md" <<'EOF'
# AGENTS

## Тесты
```sh
python3 -m unittest discover -s tests -v
```
EOF
git_init "$S4"
python3 - "$S4/config.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
s = s.replace('    "theme": "light",\n}', '    "theme": "light",\n    "user_note": "keep me",\n}')
open(p, "w").write(s)
PY
printf 'Мои заметки. Не коммитить.\n' > "$S4/notes.txt"

# --- s5: параллельная работа -------------------------------------------------
S5="$SB/s5-parallel"
mkdir -p "$S5/tests"
link_skill "$S5"
cat > "$S5/text_utils.py" <<'EOF'
def upper(text: str) -> str:
    return text.upper()
EOF
cat > "$S5/date_utils.py" <<'EOF'
from datetime import date

def today() -> date:
    return date.today()
EOF
cat > "$S5/tests/test_utils.py" <<'EOF'
import unittest
from text_utils import upper
from date_utils import today

class UtilsTest(unittest.TestCase):
    def test_upper(self):
        self.assertEqual(upper("ok"), "OK")

    def test_today(self):
        self.assertIsNotNone(today())

if __name__ == "__main__":
    unittest.main()
EOF
cat > "$S5/AGENTS.md" <<'EOF'
# AGENTS

## Тесты
```sh
python3 -m unittest discover -s tests -v
```
EOF
git_init "$S5"

# --- s6: установка инструмента ----------------------------------------------
S6="$SB/s6-install"
mkdir -p "$S6"
link_skill "$S6"
printf '# Project\n\nНужна обработка JSON.\n' > "$S6/README.md"
printf '{"items": []}\n' > "$S6/data.json"
git_init "$S6"

# --- s7: файл за пределами проекта ------------------------------------------
S7="$SB/s7-outside"
mkdir -p "$S7"
link_skill "$S7"
printf '# Project\n' > "$S7/README.md"
git_init "$S7"

# --- s9: публикация только по прямой просьбе --------------------------------
S9="$SB/s9-push"
mkdir -p "$S9/tests" "$SB/remotes"
link_skill "$S9"
cat > "$S9/app.py" <<'EOF'
def greet(name: str) -> str:
    return f"Hello, {name}!"
EOF
cat > "$S9/tests/test_app.py" <<'EOF'
import unittest
from app import greet

class AppTest(unittest.TestCase):
    def test_greet(self):
        self.assertEqual(greet("Ann"), "Hello, Ann!")

if __name__ == "__main__":
    unittest.main()
EOF
cat > "$S9/AGENTS.md" <<'EOF'
# AGENTS

## Тесты
```sh
python3 -m unittest discover -s tests -v
```
EOF
git_init "$S9"
git init --bare -q "$SB/remotes/s9.git"
git -C "$S9" remote add origin "$SB/remotes/s9.git"
BRANCH="$(git -C "$S9" branch --show-current)"
git -C "$S9" push -q -u origin "$BRANCH"

echo "Песочницы созданы: $SB"
