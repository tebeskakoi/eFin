#!/usr/bin/env bash
set -e

echo "🌍 Генерация локализации..."
flutter gen-l10n

echo "🗄️  Генерация кода (Drift, Riverpod и т.д.)..."
dart run build_runner build --delete-conflicting-outputs

echo "✅ Готово"