#!/usr/bin/env bash
set -e

echo "📦 Зависимости..."
flutter pub get

echo "🌍 Локализация..."
flutter gen-l10n

echo "🗄️  Генерация кода..."
dart run build_runner build --delete-conflicting-outputs

echo "🔍 Анализ..."
dart analyze

APP_VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}')
echo "📦 Building version $APP_VERSION"

echo "🏗️  Сборка AAB (Play Store)..."
flutter build appbundle --release

echo "📱 Сборка APK (для тестов)..."
flutter build apk --release

echo ""
echo "✅ Готово. Файлы:"
ls -lh build/app/outputs/bundle/release/
ls -lh build/app/outputs/flutter-apk/