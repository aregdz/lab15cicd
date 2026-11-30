# Лабораторная работа № 15 — CI/CD для встроенной системы (кросс-компиляция)

**Выполнил:** Джараян Арег. **Базовый уровень, вариант № 1:** STM32F103C8 (Blue Pill), Bare Metal, ARM GCC `arm-none-eabi-gcc`.

Проект реализует мигание встроенным светодиодом PC13. GitHub Actions запускает модульные тесты на компьютере x86-64, компилирует код для микроконтроллера ARM Cortex-M3, создаёт бинарные файлы и сохраняет их как артефакты.

## Структура

- `firmware/main.c` — работа с GPIOC PC13 и переключение LED;
- `firmware/logic.c`, `logic.h` — функция изменения логического состояния LED;
- `firmware/startup.s` — таблица векторов и начальный запуск;
- `firmware/stm32f103c8.ld` — карта памяти 64 КБ Flash, 20 КБ RAM;
- `Makefile` — сборка `.elf`, `.bin`, `.hex`, `.map`, `.lst`;
- `tests/test_logic.c` — 3 теста функции LED на хосте;
- `scripts/verify_firmware.py` — проверка ELF, векторов ARM и размера прошивки;
- `.github/workflows/firmware.yml` — автоматическая сборка и сохранение файлов.

## Проверка локально (Linux)

```bash
sudo apt-get update
sudo apt-get install gcc-arm-none-eabi binutils-arm-none-eabi make gcc
make test
make clean && make all
make verify
python3 scripts/verify_firmware.py
```

Результаты компиляции находятся в `build/`: `firmware.elf`, `firmware.bin`, `firmware.hex`, `firmware.map`, `firmware.lst`. Файлы `version.txt` и `SHA256SUMS` создаются в GitHub Actions.

## Где проверить работу

[GitHub Actions — ARM Firmware CI](https://github.com/aregdz/lab15cicd/actions)

В запуске `host-tests` выполняются 3 теста, `cross-compile` производит прошивку и проверяет архитектуру, `artifact-check` скачивает результат и проверяет контрольные суммы. Архив называется `stm32f103c8-firmware`.

**Важно:** создание файлов прошивки и проверка их структуры не означают, что прошивка была загружена на физическую STM32. Аппаратное тестирование в этой лабораторной не выполняется.
