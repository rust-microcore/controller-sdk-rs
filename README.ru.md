> English version (authoritative): [README.md](README.md)

# 🦀 Microcore Controller SDK (Rust)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> **В разработке, пользоваться пока нечем.** Это порт на Rust оригинального
> [Microcore Controller SDK](https://github.com/go-microcore/controller-sdk), написанного на Go.
> Пока в репозитории правила проекта, проверки и черновик спеки. Кода крейтов
> нет: он появится после одобрения спеки. API и структура будут меняться.

Контроллер — сервис Microcore, который знает, какие сервисы запущены и какие операции они
предлагают. Этот SDK подключает к нему сервис на Rust. Сам контроллер остаётся на Go и не
переписывается.

## Что будет уметь
- **Регистрация:** сообщает контроллеру о запущенном экземпляре и поддерживает регистрацию.
- **Контекст операции:** любая часть сервиса видит, какая операция сейчас выполняется.
- **gRPC:** определяет операцию входящего вызова.
- **Шина сообщений:** делает то же для входящих сообщений.

## Как будет подключаться
SDK опирается на [рантайм Microcore для Rust](https://github.com/rust-microcore/runtime-rs).
Пока крейты не опубликованы, они подключаются из git. Планируемый вид, сейчас ещё не
работает:

```toml
[dependencies]
microcore-runtime = { git = "https://github.com/rust-microcore/runtime-rs" }
microcore-controller-sdk = { git = "https://github.com/rust-microcore/controller-sdk-rs" }
```

Сервис подключает только те части, которые ему нужны.

## Оригинал (источник правды)
[github.com/go-microcore/controller-sdk](https://github.com/go-microcore/controller-sdk),
тег `v1.0.0-rc.6`. Если что-то расходится — верен код оригинала.

## С чего начать
- **[`specs/project.ru.md`](specs/project.ru.md)** — правила проекта, исходная структура и
  планируемые крейты. Читать первой.
- [`specs/controller-sdk.ru.md`](specs/controller-sdk.ru.md) — черновик спеки SDK.
- `make check` — все проверки, те же, что в CI.

## License

This project is licensed under the terms of the [MIT License](LICENSE).

Copyright (c) 2025 Microcore (оригинал на Go)\
Copyright (c) 2026 rust-microcore (этот порт)
