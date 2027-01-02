> English version (authoritative): [project.md](project.md)

# controller-sdk-rs — проект (читать первой)

Порт Controller SDK с Go на Rust. Цель — чтобы в порте узнавалась структура
оригинала (Microcore, Go, https://github.com/go-microcore/controller-sdk): те же папки и
имена, тот же контракт; различия — только там, где в Rust принято иначе. Это
корневая спека: правила и структура живут здесь, без дублей. `CLAUDE.md` отправляет
сюда, `controller-sdk.md` — о том, что делает SDK.

**Границы.** Переносим только рантайм и SDK — чтобы сервисы на Rust работали в
инфраструктуре Microcore. Сервисы оригинала (auth, controller, audit и прочие)
остаются на Go, их не переписываем.

## Источник правды
- Репозиторий оригинала: https://github.com/go-microcore/controller-sdk
- Тег `v1.0.0-rc.6`, коммит `4daf0214ba523f928b12adbf3f86a52c9f26ef0f` (13 дек 2026).
- **Если спека расходится с кодом оригинала — верен код.**
- На чём построен сам оригинал (его `go.mod`): `runtime v1.0.0-beta.2`, `controller-contract v1.2.0`, `controller-service v1.0.0-rc.6`.

## Исходная структура рядом с планируемой
Папка Go → крейт по тому же пути в `crates/`. Через дефис пишется только имя
пакета. Вложенные папки Go → модули внутри крейта, имена те же. Дерево — план:
крейтов пока нет, они появятся после одобрения спеки.

```
controller-sdk-rs/crates/
  client/worker/         microcore-controller-sdk-client-worker
  context/               microcore-controller-sdk-context
  grpc/interceptor/      microcore-controller-sdk-grpc-interceptor
  messaging/middleware/  microcore-controller-sdk-messaging-middleware
  controller-sdk/        microcore-controller-sdk   (umbrella)
```

| Папка Go | Крейт (путь) | Модули внутри |
|---|---|---|
| `client/worker` | `crates/client/worker` | — |
| `context` | `crates/context` | — |
| `grpc/interceptor` | `crates/grpc/interceptor` | `methods` |
| `messaging/middleware` | `crates/messaging/middleware` | — |
| — (модуль целиком) | `crates/controller-sdk` | реэкспорт + features |

## Зависимости между SDK
```
runtime-rs <- controller-sdk-rs <- auth-sdk-rs <- audit-sdk-rs
```
Как в оригинале: controller нужен только рантайм, auth нужен controller, audit нужны и
auth, и controller. Этот SDK — первый в цепочке.

## Где что лежит у нас
- `specs/` — спеки: **`project.md` (эта, первая)**, `controller-sdk.md` (SDK целиком),
  `template.md` (шаблон), позже — по одной на крейт.
- `.claude/skills/` — навыки агентов: `spec-to-tests`, `tests-to-impl`, `rust-api`.
- `crates/` — крейты SDK (появляются после одобрения спеки; сейчас папки нет).
- `CLAUDE.md` — короткая памятка агенту, ведёт сюда.
- `scripts/checks.sh`, `Makefile`, `.github/workflows/ci.yml`, `deny.toml`, `rustfmt.toml` — проверки.

## Правила
- **Порядок:** спека → одобрение спеки (approved) → тесты (задают интерфейс) →
  реализация. Тесты пишет `spec-to-tests`, реализацию `tests-to-impl`; тесты и
  публичные сигнатуры не меняются без явного согласия мейнтейнера.
- **На баг сначала тест:** падающий тест, который его воспроизводит, потом
  исправление; тест остаётся навсегда.
- **Только через рантайм:** логи, конфигурация, ошибки, gRPC, шина, телеметрия и
  остановка берутся из `microcore-runtime`
  (https://github.com/rust-microcore/runtime-rs). Библиотеки, которые он оборачивает,
  сюда зависимостями не добавляются: так библиотеку можно заменить в одном месте.
  Если рантайму чего-то не хватает, сначала это появляется в нём. Библиотеку для
  задачи, которую рантайм не закрывает, называет спека крейта.
- **Контракты как есть:** сообщения и `.proto` — оригинала, без изменений, чтобы SDK
  работал с сервисами оригинала. Детали и ловушки — в `specs/contracts.md` рантайма.
- **Что наружу:** те же части, что в оригинале. Библиотека шины остаётся скрытой за
  рантаймом.
- **Строгие проверки:** `make check` (fmt, clippy pedantic `-D warnings`, тесты,
  docs, cargo-deny); то же в CI на каждый PR. `unsafe` запрещён.
- **main не трогаем:** работаем в ветках `claude/…` через PR, мёржит мейнтейнер.

## Фазы и хуки (спека → тесты → код)
`specs/controller-sdk.md` описывает весь SDK; она же служит спекой крейта-зонтика
`crates/controller-sdk`. У каждого другого крейта своя `specs/<крейт>.md`, где `/` в пути
заменён на `-`. Статус крейта — строкой `Статус:` в его спеке:
- **draft** (или спеки нет) — файлы в `crates/<крейт>` править нельзя.
- **approved** — ставит мейнтейнер, когда спека одобрена; можно тесты и сигнатуры с `todo!()`
  (фаза тестов). Агент сам approved не ставит.
- **tests-ready** — ставится, когда тесты закоммичены отдельным коммитом; можно
  писать код, тесты (`<крейт>/tests/`) заблокированы.

Спека, тесты и код — отдельными коммитами, чтобы код откатывался без них. Рамки
держат хуки Claude Code (`.claude/settings.json`): `PreToolUse` — гейт по статусу
(папку в `crates/`, которой нет в планируемом дереве, он тоже не пропускает);
`Stop` — проверки на «готово» (фаза кода — полный `scripts/checks.sh`, фаза тестов —
быстрый, т.к. тесты красные намеренно; при отсутствии изменений в `crates/` не
гоняет; на повторной остановке выпускает, чтобы можно было запросить одобрение).
git-хуки (pre-commit/pre-push) ставит `SessionStart` и любая цель make. Тесты держи
в `<крейт>/tests/`: файловый хук не отличит тесты в `src` под `#[cfg(test)]` от кода.

Новый крейт добавляется в `members` корневого `Cargo.toml` и несёт
`[lints] workspace = true`; без любого из двух `scripts/checks.sh` падает.

## Защита тестов
`PreToolUse` не даёт реализатору править тесты в фазе кода, git-хуки и CI гоняют
полный прогон. Это обходится через shell (`--no-verify`, запуск cargo/git мимо
Claude Code, правка другим инструментом). Жёсткая страховка — CI на PR.
