#!/usr/bin/env bash
set -e

echo "🧹 Очистка..."
flutter clean

echo "📦 Зависимости..."
flutter pub get

echo "🌍 Локализация..."
flutter gen-l10n

echo "🗄️  Генерация кода..."
dart run build_runner build --delete-conflicting-outputs

echo "🔍 Анализ..."
dart analyze

echo "🏗️  Сборка APK..."
flutter build apk --release --split-per-abi

echo ""
echo "✅ Готово. Файлы:"
ls -lh build/app/outputs/flutter-apk/