#!/usr/bin/env bash
set -e

echo "🎨 Форматирование..."
dart format .

echo "🔧 Автофиксы..."
dart fix --apply

echo "🔍 Анализ..."
dart analyze

echo ""
read -p "📝 Сообщение коммита: " msg

if [ -z "$msg" ]; then
  echo "❌ Пустое сообщение, отмена"
  exit 1
fi

git add .
git commit -m "$msg"

echo ""
echo "✅ Закоммичено"
git log -1 --oneline