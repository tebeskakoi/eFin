#!/usr/bin/env bash
set -e

echo "🧹 Очистка Flutter..."
flutter clean

echo "🧹 Очистка build_runner..."
dart run build_runner clean

echo "📦 Установка зависимостей..."
flutter pub get

echo "✅ Готово"