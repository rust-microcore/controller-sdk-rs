---
name: rust-api
description: Короткий чек-лист правил публичного API по официальным Rust API Guidelines. Что ловит наш линтер (проверено), а что надо смотреть глазами. Применяется и к тестам/сигнатурам (spec-to-tests), и к реализации (tests-to-impl).
---

> English version (authoritative): [SKILL.md](SKILL.md)

# Правила публичного API (Rust API Guidelines)

Источник (официальный чек-лист): https://rust-lang.github.io/api-guidelines/checklist.html
Здесь — выжимка под этот проект. Полный список — по ссылке.

## Ловит линтер (проверено на нашем конфиге) — чинить до зелёного
- Именование `snake_case`/`CamelCase`/`SCREAMING_SNAKE` (C-CASE; rustc).
- Правильный `self` у конверсий (C-CONV; clippy `wrong_self_convention`).
- `Debug` у публичных типов (C-DEBUG; `missing_debug_implementations`, включён в Cargo.toml).
- Документация у публичных элементов (`missing_docs`, включён).
- `ptr_arg`, лишние касты и прочее из clippy `all` + `pedantic` (`-D warnings`).

Только эти пункты гарантированно валят сборку. Всё, что ниже, линтер НЕ ловит —
это на ревью.

## Смотрим глазами — линтер не поймёт
- **C-GETTER**: геттеры без префикса `get_` (нет линта на это).
- **C-QUESTION-MARK**: в примерах `?`, а не `unwrap`/`panic`.
- **C-ITER**: итераторы `iter`/`iter_mut`/`into_iter`.
- **C-COMMON-TRAITS**: где уместно — `Clone`, `Eq`, `Hash`, `Default`, `PartialOrd`.
- **C-CONV-TRAITS**: конверсии через `From`/`TryFrom`/`AsRef`, а не свои методы.
- **C-NEWTYPE**: типобезопасность newtype вместо «голых» `bool`/`String`.
- **C-BUILDER**: билдер для сложной конструкции.
- **C-GOOD-ERR**: осмысленные типы ошибок (`Error`/`Display`, источник через `source`).
- **C-SEND-SYNC**: типы `Send`/`Sync`, где возможно; задокументировать, если нет.
- **C-STRUCT-PRIVATE**: приватные поля у структур, доступ через методы.
- **C-SEALED**: запечатать трейты, которые не должны реализовывать снаружи.
- **C-FAILURE**: документировать `# Errors`, `# Panics`, `# Safety`.
- **C-NO-OUT**: без out-параметров, возвращаем значение/кортеж.

## Наше поверх гайдлайнов
- `unsafe` запрещён (`unsafe_code = "forbid"`).
- Что наружу, а что скрыто — как в оригинале, см. `specs/project.md`.
- Публичные сигнатуры задаёт `spec-to-tests`; `tests-to-impl` их не меняет.
