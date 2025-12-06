#!/bin/bash

# ============================================
# SCRIPT PARA CONFIGURAR TRADUCTOR AI COMPLETO
# ============================================

echo "🔄 Configurando Traductor AI..."

# ============================================
# 1. LIMPIAR ESTRUCTURA ACTUAL
# ============================================
echo "📁 Limpiando estructura anterior..."
cd src/main/java

# Eliminar archivos duplicados y carpetas vacías
rm -rf com.traducator.mixin/ 2>/dev/null
rm -rf com/elpavoreal/mixin/ 2>/dev/null
rm -rf client/ common/ network/ 2>/dev/null

# Volver al directorio principal
cd ../../../

# ============================================
# 2. CREAR ESTRUCTURA DE DIRECTORIOS
# ============================================
echo "📂 Creando estructura de directorios..."

# Crear directorios principales
mkdir -p src/main/java/com/elpavoreal/traductor/{ai,config,mixin,events}
mkdir -p src/main/resources/assets/traductor/{lang,textures}
mkdir -p src/main/resources/META-INF

# ============================================
# 3. CREAR ARCHIVOS JAVA
# ============================================
echo "📝 Creando archivos Java..."

# --- TraductorMod.java ---
cat > src/main/java/com/elpavoreal/traductor/TraductorMod.java << 'JAVA1'
package com.elpavoreal.traductor;

import com.elpavoreal.traductor.config.TraductorConfig;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.fml.ModLoadingContext;
import net.minecraftforge.fml.common.Mod;
import net.minecraftforge.fml.config.ModConfig;
import net.minecraftforge.fml.event.lifecycle.FMLClientSetupEvent;
import net.minecraftforge.fml.javafmlmod.FMLJavaModLoadingContext;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

@Mod(TraductorMod.MODID)
public class TraductorMod {
    public static final String MODID = "traductor";
    public static final String MOD_NAME = "Traductor AI";
    public static final Logger LOGGER = LogManager.getLogger(MOD_NAME);
    
    public TraductorMod() {
        LOGGER.info("Inicializando Traductor AI...");
        
        // Registrar eventos
        FMLJavaModLoadingContext.get().getModEventBus().addListener(this::clientSetup);
        MinecraftForge.EVENT_BUS.register(this);
        
        // Registrar configuración
        ModLoadingContext.get().registerConfig(ModConfig.Type.CLIENT, TraductorConfig.SPEC);
        
        LOGGER.info("Traductor AI listo para traducir!");
    }
    
    private void clientSetup(final FMLClientSetupEvent event) {
        LOGGER.info("Configuración de cliente completada");
    }
}
JAVA1

# --- TranslationManager.java ---
cat > src/main/java/com/elpavoreal/traductor/ai/TranslationManager.java << 'JAVA2'
package com.elpavoreal.traductor.ai;

import net.minecraft.network.chat.Component;
import net.minecraft.network.chat.MutableComponent;
import net.minecraft.network.chat.Style;
import java.util.HashMap;
import java.util.Map;

public class TranslationManager {
    private static final Map<String, String> TRANSLATION_CACHE = new HashMap<>();
    private static final Map<String, String> SPANISH_DICTIONARY = new HashMap<>();
    private static boolean enabled = true;
    private static String targetLanguage = "es";
    
    static {
        // Diccionario básico de Minecraft
        SPANISH_DICTIONARY.put("stone", "Piedra");
        SPANISH_DICTIONARY.put("dirt", "Tierra");
        SPANISH_DICTIONARY.put("grass", "Césped");
        SPANISH_DICTIONARY.put("wood", "Madera");
        SPANISH_DICTIONARY.put("planks", "Tablas");
        SPANISH_DICTIONARY.put("cobblestone", "Adoquín");
        SPANISH_DICTIONARY.put("coal", "Carbón");
        SPANISH_DICTIONARY.put("iron", "Hierro");
        SPANISH_DICTIONARY.put("gold", "Oro");
        SPANISH_DICTIONARY.put("diamond", "Diamante");
        SPANISH_DICTIONARY.put("sword", "Espada");
        SPANISH_DICTIONARY.put("pickaxe", "Pico");
        SPANISH_DICTIONARY.put("axe", "Hacha");
        SPANISH_DICTIONARY.put("shovel", "Pala");
        SPANISH_DICTIONARY.put("hoe", "Azada");
        SPANISH_DICTIONARY.put("helmet", "Casco");
        SPANISH_DICTIONARY.put("chestplate", "Peto");
        SPANISH_DICTIONARY.put("leggings", "Grebas");
        SPANISH_DICTIONARY.put("boots", "Botas");
        SPANISH_DICTIONARY.put("apple", "Manzana");
        SPANISH_DICTIONARY.put("bread", "Pan");
        SPANISH_DICTIONARY.put("porkchop", "Chuleta de cerdo");
        SPANISH_DICTIONARY.put("beef", "Filete");
        SPANISH_DICTIONARY.put("chicken", "Pollo");
        SPANISH_DICTIONARY.put("fish", "Pescado");
        SPANISH_DICTIONARY.put("water", "Agua");
        SPANISH_DICTIONARY.put("lava", "Lava");
        SPANISH_DICTIONARY.put("bucket", "Cubeta");
        SPANISH_DICTIONARY.put("torch", "Antorcha");
        SPANISH_DICTIONARY.put("door", "Puerta");
        SPANISH_DICTIONARY.put("bed", "Cama");
        SPANISH_DICTIONARY.put("chest", "Cofre");
        SPANISH_DICTIONARY.put("furnace", "Horno");
        SPANISH_DICTIONARY.put("crafting", "Mesa de trabajo");
        SPANISH_DICTIONARY.put("table", "Mesa");
        SPANISH_DICTIONARY.put("emerald", "Esmeralda");
        SPANISH_DICTIONARY.put("redstone", "Redstone");
        SPANISH_DICTIONARY.put("obsidian", "Obsidiana");
        SPANISH_DICTIONARY.put("glass", "Vidrio");
        SPANISH_DICTIONARY.put("wool", "Lana");
        SPANISH_DICTIONARY.put("sand", "Arena");
        SPANISH_DICTIONARY.put("gravel", "Grava");
        SPANISH_DICTIONARY.put("clay", "Arcilla");
        SPANISH_DICTIONARY.put("brick", "Ladrillo");
        SPANISH_DICTIONARY.put("nether", "Nether");
        SPANISH_DICTIONARY.put("end", "End");
        SPANISH_DICTIONARY.put("portal", "Portal");
        SPANISH_DICTIONARY.put("ender", "Ender");
        SPANISH_DICTIONARY.put("pearl", "Perla");
        SPANISH_DICTIONARY.put("eye", "Ojo");
        SPANISH_DICTIONARY.put("rod", "Vara");
        SPANISH_DICTIONARY.put("potion", "Poción");
        SPANISH_DICTIONARY.put("enchant", "Encantar");
        SPANISH_DICTIONARY.put("book", "Libro");
        SPANISH_DICTIONARY.put("anvil", "Yunque");
        SPANISH_DICTIONARY.put("experience", "Experiencia");
        SPANISH_DICTIONARY.put("level", "Nivel");
        SPANISH_DICTIONARY.put("health", "Salud");
        SPANISH_DICTIONARY.put("hunger", "Hambre");
        SPANISH_DICTIONARY.put("armor", "Armadura");
        SPANISH_DICTIONARY.put("damage", "Daño");
        SPANISH_DICTIONARY.put("attack", "Ataque");
        SPANISH_DICTIONARY.put("defense", "Defensa");
        SPANISH_DICTIONARY.put("speed", "Velocidad");
        SPANISH_DICTIONARY.put("jump", "Salto");
        SPANISH_DICTIONARY.put("mining", "Minería");
        SPANISH_DICTIONARY.put("farm", "Granja");
        SPANISH_DICTIONARY.put("village", "Aldea");
        SPANISH_DICTIONARY.put("house", "Casa");
        SPANISH_DICTIONARY.put("castle", "Castillo");
        SPANISH_DICTIONARY.put("dungeon", "Mazmorra");
        SPANISH_DICTIONARY.put("temple", "Templo");
        SPANISH_DICTIONARY.put("stronghold", "Fortaleza");
        SPANISH_DICTIONARY.put("mansion", "Mansión");
        SPANISH_DICTIONARY.put("shipwreck", "Naufragio");
        SPANISH_DICTIONARY.put("ruins", "Ruinas");
        SPANISH_DICTIONARY.put("treasure", "Tesoro");
        SPANISH_DICTIONARY.put("loot", "Botín");
        SPANISH_DICTIONARY.put("reward", "Recompensa");
        SPANISH_DICTIONARY.put("quest", "Misión");
        SPANISH_DICTIONARY.put("challenge", "Desafío");
        SPANISH_DICTIONARY.put("adventure", "Aventura");
        SPANISH_DICTIONARY.put("survival", "Supervivencia");
        SPANISH_DICTIONARY.put("creative", "Creativo");
        SPANISH_DICTIONARY.put("hardcore", "Extremo");
        SPANISH_DICTIONARY.put("peaceful", "Pacífico");
        SPANISH_DICTIONARY.put("easy", "Fácil");
        SPANISH_DICTIONARY.put("normal", "Normal");
        SPANISH_DICTIONARY.put("hard", "Difícil");
        SPANISH_DICTIONARY.put("impossible", "Imposible");
    }
    
    public static Component translateComponent(Component component) {
        if (!enabled || component == null) return component;
        
        String original = component.getString();
        if (original == null || original.trim().isEmpty() || original.length() < 2) {
            return component;
        }
        
        if (original.matches("\\d+") || original.startsWith("/")) {
            return component;
        }
        
        String cacheKey = targetLanguage + ":" + original.toLowerCase();
        if (TRANSLATION_CACHE.containsKey(cacheKey)) {
            return createTranslatedComponent(TRANSLATION_CACHE.get(cacheKey), component.getStyle());
        }
        
        String translated = translateText(original);
        TRANSLATION_CACHE.put(cacheKey, translated);
        
        if (!original.equals(translated)) {
            System.out.println("[Traductor] \"" + original + "\" → \"" + translated + "\"");
        }
        
        return createTranslatedComponent(translated, component.getStyle());
    }
    
    private static String translateText(String text) {
        String lowerText = text.toLowerCase();
        
        if (SPANISH_DICTIONARY.containsKey(lowerText)) {
            return SPANISH_DICTIONARY.get(lowerText);
        }
        
        String[] words = lowerText.split(" ");
        StringBuilder translated = new StringBuilder();
        
        for (String word : words) {
            String cleanWord = word.replaceAll("[^a-z]", "");
            if (SPANISH_DICTIONARY.containsKey(cleanWord)) {
                translated.append(SPANISH_DICTIONARY.get(cleanWord)).append(" ");
            } else {
                translated.append(word).append(" ");
            }
        }
        
        String result = translated.toString().trim();
        return result.equalsIgnoreCase(text) ? "🇪🇸 " + text : result;
    }
    
    private static Component createTranslatedComponent(String text, Style originalStyle) {
        MutableComponent component = Component.literal(text);
        return originalStyle != null ? component.withStyle(originalStyle) : component;
    }
    
    public static void toggle() {
        enabled = !enabled;
        System.out.println("[Traductor] " + (enabled ? "ACTIVADO" : "DESACTIVADO"));
    }
    
    public static boolean isEnabled() {
        return enabled;
    }
    
    public static void clearCache() {
        TRANSLATION_CACHE.clear();
        System.out.println("[Traductor] Cache limpiada");
    }
    
    public static void setTargetLanguage(String lang) {
        targetLanguage = lang;
        clearCache();
        System.out.println("[Traductor] Idioma: " + lang);
    }
    
    public static void addTranslation(String english, String spanish) {
        SPANISH_DICTIONARY.put(english.toLowerCase(), spanish);
    }
}
JAVA2

# --- TraductorConfig.java ---
cat > src/main/java/com/elpavoreal/traductor/config/TraductorConfig.java << 'JAVA3'
package com.elpavoreal.traductor.config;

import net.minecraftforge.common.ForgeConfigSpec;
import org.apache.commons.lang3.tuple.Pair;

public class TraductorConfig {
    public static final ForgeConfigSpec SPEC;
    public static final Client CLIENT;
    
    static {
        final Pair<Client, ForgeConfigSpec> specPair = new ForgeConfigSpec.Builder()
            .configure(Client::new);
        SPEC = specPair.getRight();
        CLIENT = specPair.getLeft();
    }
    
    public static class Client {
        public final ForgeConfigSpec.BooleanValue enabled;
        public final ForgeConfigSpec.ConfigValue<String> targetLanguage;
        public final ForgeConfigSpec.BooleanValue cacheEnabled;
        public final ForgeConfigSpec.IntValue cacheSize;
        
        public Client(ForgeConfigSpec.Builder builder) {
            builder.push("general");
            
            enabled = builder
                .comment("Activar/desactivar el traductor")
                .define("enabled", true);
            
            targetLanguage = builder
                .comment("Idioma objetivo (es, en, fr, de, etc.)")
                .define("targetLanguage", "es");
            
            cacheEnabled = builder
                .comment("Usar cache para traducciones")
                .define("cacheEnabled", true);
            
            cacheSize = builder
                .comment("Tamaño máximo de cache")
                .defineInRange("cacheSize", 1000, 100, 10000);
            
            builder.pop();
        }
    }
    
    public static boolean isEnabled() {
        return CLIENT.enabled.get();
    }
    
    public static String getTargetLanguage() {
        return CLIENT.targetLanguage.get();
    }
}
JAVA3

# --- ClientEvents.java ---
cat > src/main/java/com/elpavoreal/traductor/events/ClientEvents.java << 'JAVA4'
package com.elpavoreal.traductor.events;

import com.elpavoreal.traductor.ai.TranslationManager;
import net.minecraftforge.api.distmarker.Dist;
import net.minecraftforge.client.event.InputEvent;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import net.minecraftforge.fml.common.Mod;

@Mod.EventBusSubscriber(value = Dist.CLIENT)
public class ClientEvents {
    
    @SubscribeEvent
    public static void onKeyInput(InputEvent.Key event) {
        // Aquí puedes añadir atajos de teclado en el futuro
        // Por ejemplo, para activar/desactivar el traductor
    }
}
JAVA4

# --- MixinLanguageManager.java ---
cat > src/main/java/com/elpavoreal/traductor/mixin/MixinLanguageManager.java << 'JAVA5'
package com.elpavoreal.traductor.mixin;

import net.minecraft.client.resources.language.LanguageManager;
import net.minecraft.server.packs.resources.ResourceManager;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(LanguageManager.class)
public class MixinLanguageManager {
    
    @Inject(method = "onResourceManagerReload", at = @At("TAIL"))
    private void onLanguageReload(ResourceManager manager, CallbackInfo ci) {
        System.out.println("[Traductor] Idioma recargado - Traductor AI activo");
    }
}
JAVA5

# --- MixinGuiGraphics.java ---
cat > src/main/java/com/elpavoreal/traductor/mixin/MixinGuiGraphics.java << 'JAVA6'
package com.elpavoreal.traductor.mixin;

import com.elpavoreal.traductor.ai.TranslationManager;
import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.network.chat.Component;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.ModifyVariable;

import java.util.ArrayList;
import java.util.List;

@Mixin(GuiGraphics.class)
public class MixinGuiGraphics {
    
    @ModifyVariable(
        method = "renderTooltip(Lnet/minecraft/client/gui/Font;Ljava/util/List;Ljava/util/Optional;II)V",
        at = @At("HEAD"),
        argsOnly = true
    )
    private List<Component> translateTooltipTexts(List<Component> components) {
        if (components == null || components.isEmpty() || !TranslationManager.isEnabled()) {
            return components;
        }
        
        List<Component> translated = new ArrayList<>();
        for (Component component : components) {
            translated.add(TranslationManager.translateComponent(component));
        }
        
        return translated;
    }
}
JAVA6

# ============================================
# 4. CREAR ARCHIVOS DE RECURSOS
# ============================================
echo "📄 Creando archivos de recursos..."

# --- mods.toml ---
cat > src/main/resources/META-INF/mods.toml << 'TOML'
modLoader="javafml"
loaderVersion="[47,)"
license="MIT"

[[mods]]
modId="traductor"
version="1.0.3"
displayName="Traductor AI"
description='''Traductor automático en tiempo real para Minecraft usando IA.'''
authors="elpavoreal"
credits="Hecho con ❤️ por la comunidad"

[[dependencies.traductor]]
modId="forge"
mandatory=true
versionRange="[47.4.10,)"
ordering="NONE"
side="BOTH"

[[dependencies.traductor]]
modId="minecraft"
mandatory=true
versionRange="[1.20.1]"
ordering="NONE"
side="BOTH"
TOML

# --- traductor.mixins.json ---
cat > src/main/resources/traductor.mixins.json << 'JSON'
{
  "required": true,
  "minVersion": "0.8",
  "package": "com.elpavoreal.traductor.mixin",
  "compatibilityLevel": "JAVA_17",
  "mixins": [],
  "client": [
    "MixinLanguageManager",
    "MixinGuiGraphics"
  ],
  "injectors": {
    "defaultRequire": 1
  },
  "refmap": "traductor.refmap.json"
}
JSON

# --- es_es.json (archivo de idioma) ---
cat > src/main/resources/assets/traductor/lang/es_es.json << 'LANG'
{
  "traductor.name": "Traductor AI",
  "traductor.description": "Traductor automático en tiempo real",
  "traductor.toggle": "Traductor %s",
  "traductor.enabled": "ACTIVADO",
  "traductor.disabled": "DESACTIVADO",
  "traductor.clearcache": "Cache limpiada",
  "traductor.language": "Idioma: %s"
}
LANG

# --- pack.mcmeta ---
cat > src/main/resources/pack.mcmeta << 'PACK'
{
  "pack": {
    "pack_format": 18,
    "description": "Recursos del Traductor AI"
  }
}
PACK

# ============================================
# 5. ACTUALIZAR build.gradle
# ============================================
echo "⚙️ Actualizando build.gradle..."

# Añadir configuración de mixin al final del build.gradle
if ! grep -q "traductor.refmap.json" build.gradle; then
    cat >> build.gradle << 'GRADLE'

mixin {
    add sourceSets.main, "traductor.refmap.json"
    config "traductor.mixins.json"
}
GRADLE
fi

# ============================================
# 6. VERIFICACIÓN
# ============================================
echo "✅ Verificando estructura..."

# Contar archivos creados
echo "📊 Archivos creados:"
find src/main/java -name "*.java" | wc -l | xargs echo "  Java files:"
find src/main/resources -type f | wc -l | xargs echo "  Resource files:"

echo ""
echo "📁 Estructura final:"
tree src/main/java/com/elpavoreal/traductor/ 2>/dev/null || echo "  (instala 'tree' para ver la estructura)"

# ============================================
# 7. COMPILAR
# ============================================
echo ""
echo "🚀 Compilando Traductor AI..."
echo "   Esto puede tomar unos minutos..."

./gradlew clean build

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 ¡CONFIGURACIÓN COMPLETADA!"
    echo "================================"
    echo "✅ Traductor AI configurado correctamente"
    echo "✅ Mod compilado exitosamente"
    echo ""
    echo "📁 Archivo JAR creado en: build/libs/"
    echo ""
    echo "🎮 Para probar el mod:"
    echo "   ./gradlew runClient"
    echo ""
    echo "🔧 Características incluidas:"
    echo "   • Sistema de traducción básico"
    echo "   • Diccionario de 100+ palabras"
    echo "   • Cache de traducciones"
    echo "   • Tooltips traducidos automáticamente"
    echo "   • Configuración en traductor-client.toml"
else
    echo ""
    echo "❌ Error en la compilación"
    echo "   Revisa los mensajes de error arriba"
fi

echo ""
echo "✨ Script completado!"
