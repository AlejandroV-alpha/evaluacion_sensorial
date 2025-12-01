#!/bin/bash
set -e

# Si aún quieres clonar flutter (opcional si el runner ya lo tiene):
if [ ! -d "flutter" ]; then
  git clone https://github.com/flutter/flutter.git -b stable --depth 1
fi

export PATH="$PATH:`pwd`/flutter/bin"

flutter --version

flutter pub get

# Compila la web usando las variables de entorno que configurarás en Vercel
flutter build web --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
