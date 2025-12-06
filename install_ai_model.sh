#!/bin/bash

echo "🤖 Instalando modelo IA especializado para Minecraft..."

# Crear modelo personalizado para Minecraft
cat > minecraft-model.md << 'MODEL'
FROM llama2:7b

# Contexto especializado en Minecraft
SYSTEM Eres un traductor especializado en términos técnicos de Minecraft y mods.
Tu tarea es traducir términos del inglés al español manteniendo:
1. Contexto técnico del juego
2. Nombres propios (no traducir nombres de mods como "JEI")
3. Terminología específica de Minecraft
4. Consistencia con traducciones oficiales

Ejemplos:
- "stone" → "Piedra"
- "diamond_sword" → "Espada de diamante"
- "mana_pool" → "Piscina de maná"
- "redstone_dust" → "Polvo de redstone"
- "crafting_table" → "Mesa de trabajo"

No inventes términos, usa los oficiales cuando los conozcas.
MODEL

# Crear el modelo en Ollama
if command -v ollama &> /dev/null; then
    ollama create minecraft-translator -f minecraft-model.md
    echo "✅ Modelo 'minecraft-translator' creado"
else
    echo "❌ Ollama no está instalado. Ejecuta primero:"
    echo "   curl -fsSL https://ollama.com/install.sh | sh"
fi

echo ""
echo "🎮 Ahora el Traductor AI usará:"
echo "   1. Diccionario oficial de Minecraft"
echo "   2. Packs de traducción comunitarios"
echo "   3. IA local especializada (Ollama)"
echo "   4. Fallback inteligente"
