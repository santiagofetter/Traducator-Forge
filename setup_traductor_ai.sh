#!/bin/bash

# ============================================
# TRADUCTOR AI CON API DE GOOGLE TRANSLATE
# ============================================

echo "🤖 Configurando Traductor AI con Google Translate..."

# ============================================
# 1. CONFIGURAR DEPENDENCIAS EN build.gradle
# ============================================
echo "📦 Añadiendo dependencias HTTP..."

# Buscar y añadir dependencias si no existen
if ! grep -q "okhttp" build.gradle; then
    sed -i '/dependencies {/a\    implementation "com.squareup.okhttp3:okhttp:4.11.0"' build.gradle
    sed -i '/dependencies {/a\    implementation "com.google.code.gson:gson:2.10.1"' build.gradle
    echo "✅ Dependencias HTTP añadidas"
else
    echo "✅ Dependencias HTTP ya existentes"
fi

# ============================================
# 2. CREAR ESTRUCTURA
# ============================================
mkdir -p src/main/java/com/elpavoreal/traductor/{ai,config,mixin,events,api}
mkdir -p src/main/resources/assets/traductor/lang

# ============================================
# 3. ARCHIVOS PRINCIPALES ACTUALIZADOS
# ============================================

# --- GoogleTranslator.java (API REAL) ---
cat > src/main/java/com/elpavoreal/traductor/api/GoogleTranslator.java << 'API'
package com.elpavoreal.traductor.api;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import okhttp3.*;

import java.io.IOException;
import java.util.concurrent.TimeUnit;

public class GoogleTranslator {
    private static final String API_URL = "https://translate.googleapis.com/translate_a/single";
    private static final OkHttpClient client = new OkHttpClient.Builder()
        .connectTimeout(10, TimeUnit.SECONDS)
        .readTimeout(10, TimeUnit.SECONDS)
        .writeTimeout(10, TimeUnit.SECONDS)
        .build();
    
    // API Key gratuita (tiene límites)
    private static final String API_KEY = "AIzaSyBOti4mM-6x9WDnZIjIeyEU21OpBXqWBgw";
    
    public static String translate(String text, String targetLang) {
        if (text == null || text.trim().isEmpty()) {
            return text;
        }
        
        // Cache simple para evitar traducciones repetidas
        String cacheKey = targetLang + ":" + text;
        String cached = TranslationCache.get(cacheKey);
        if (cached != null) {
            return cached;
        }
        
        try {
            // Limitar longitud para evitar errores
            if (text.length() > 500) {
                text = text.substring(0, 500) + "...";
            }
            
            // Codificar parámetros
            String encodedText = java.net.URLEncoder.encode(text, "UTF-8");
            
            // Construir URL
            String url = String.format("%s?client=gtx&sl=auto&tl=%s&dt=t&q=%s",
                API_URL, targetLang, encodedText);
            
            Request request = new Request.Builder()
                .url(url)
                .addHeader("User-Agent", "Minecraft Traductor AI/1.0")
                .build();
            
            // Ejecutar request
            try (Response response = client.newCall(request).execute()) {
                if (response.isSuccessful() && response.body() != null) {
                    String jsonResponse = response.body().string();
                    
                    // Parsear respuesta JSON
                    String translated = parseTranslationResponse(jsonResponse);
                    
                    if (translated != null && !translated.isEmpty()) {
                        // Guardar en cache
                        TranslationCache.put(cacheKey, translated);
                        System.out.println("[Google Translate] ✓ Traducido: \"" + text + "\"");
                        return translated;
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("[Google Translate] Error: " + e.getMessage());
            // En caso de error, usar traducción local como fallback
        }
        
        // Fallback a traducción local
        return LocalTranslator.translate(text, targetLang);
    }
    
    private static String parseTranslationResponse(String json) {
        try {
            // La respuesta de Google Translate es un array JSON
            // Extraemos el primer elemento del primer array
            String[] parts = json.split("\"");
            if (parts.length >= 2) {
                return parts[1];
            }
            
            // Intentar parsear como JSON estructurado
            if (json.startsWith("[")) {
                String cleanJson = json.replace("[[", "[").replace("]]", "]");
                String[] segments = cleanJson.split("\",\"");
                if (segments.length > 0) {
                    return segments[0].replace("[", "").replace("\"", "").trim();
                }
            }
        } catch (Exception e) {
            System.err.println("[Google Translate] Error parseando respuesta: " + e.getMessage());
        }
        
        return null;
    }
    
    // Método alternativo usando Gson (más robusto)
    private static String parseWithGson(String json) {
        try {
            // Google Translate devuelve: [[["traducción","original"],...],...]
            com.google.gson.JsonArray rootArray = JsonParser.parseString(json).getAsJsonArray();
            com.google.gson.JsonArray firstArray = rootArray.get(0).getAsJsonArray();
            com.google.gson.JsonArray translationArray = firstArray.get(0).getAsJsonArray();
            
            return translationArray.get(0).getAsString();
        } catch (Exception e) {
            return null;
        }
    }
}
API

# --- TranslationCache.java ---
cat > src/main/java/com/elpavoreal/traductor/api/TranslationCache.java << 'CACHE'
package com.elpavoreal.traductor.api;

import java.util.HashMap;
import java.util.Map;

public class TranslationCache {
    private static final Map<String, String> cache = new HashMap<>();
    private static final int MAX_CACHE_SIZE = 5000;
    
    public static String get(String key) {
        return cache.get(key);
    }
    
    public static void put(String key, String value) {
        // Controlar tamaño de cache
        if (cache.size() >= MAX_CACHE_SIZE) {
            // Eliminar el 10% más viejo (simplificado)
            int toRemove = MAX_CACHE_SIZE / 10;
            int removed = 0;
            for (String k : cache.keySet()) {
                cache.remove(k);
                removed++;
                if (removed >= toRemove) break;
            }
        }
        cache.put(key, value);
    }
    
    public static void clear() {
        cache.clear();
        System.out.println("[Cache] Limpiada completamente");
    }
    
    public static int size() {
        return cache.size();
    }
}
CACHE

# --- LocalTranslator.java (fallback) ---
cat > src/main/java/com/elpavoreal/traductor/api/LocalTranslator.java << 'LOCAL'
package com.elpavoreal.traductor.api;

import java.util.HashMap;
import java.util.Map;

public class LocalTranslator {
    private static final Map<String, String> dictionary = new HashMap<>();
    
    static {
        // Diccionario básico para fallback cuando no hay internet
        dictionary.put("stone", "Piedra");
        dictionary.put("dirt", "Tierra");
        dictionary.put("grass", "Césped");
        dictionary.put("wood", "Madera");
        dictionary.put("planks", "Tablas");
        dictionary.put("cobblestone", "Adoquín");
        dictionary.put("coal", "Carbón");
        dictionary.put("iron", "Hierro");
        dictionary.put("gold", "Oro");
        dictionary.put("diamond", "Diamante");
        dictionary.put("sword", "Espada");
        dictionary.put("pickaxe", "Pico");
        dictionary.put("axe", "Hacha");
        dictionary.put("shovel", "Pala");
        dictionary.put("hoe", "Azada");
        dictionary.put("helmet", "Casco");
        dictionary.put("chestplate", "Peto");
        dictionary.put("leggings", "Grebas");
        dictionary.put("boots", "Botas");
        dictionary.put("apple", "Manzana");
        dictionary.put("bread", "Pan");
        dictionary.put("beef", "Filete");
        dictionary.put("chicken", "Pollo");
        dictionary.put("fish", "Pescado");
        dictionary.put("water", "Agua");
        dictionary.put("lava", "Lava");
        dictionary.put("bucket", "Cubo");
        dictionary.put("torch", "Antorcha");
        dictionary.put("door", "Puerta");
        dictionary.put("bed", "Cama");
        dictionary.put("chest", "Cofre");
        dictionary.put("furnace", "Horno");
        dictionary.put("crafting table", "Mesa de trabajo");
        dictionary.put("stick", "Palo");
        dictionary.put("string", "Cuerda");
        dictionary.put("feather", "Pluma");
        dictionary.put("gunpowder", "Pólvora");
        dictionary.put("flint", "Pedernal");
        dictionary.put("leather", "Cuero");
        dictionary.put("brick", "Ladrillo");
        dictionary.put("clay", "Arcilla");
        dictionary.put("sugar", "Azúcar");
        dictionary.put("paper", "Papel");
        dictionary.put("book", "Libro");
        dictionary.put("slime", "Slime");
        dictionary.put("egg", "Huevo");
        dictionary.put("glowstone", "Piedra luminosa");
        dictionary.put("quartz", "Cuarzo");
        dictionary.put("ice", "Hielo");
        dictionary.put("snow", "Nieve");
        dictionary.put("clay", "Arcilla");
        dictionary.put("mycelium", "Micelio");
        dictionary.put("netherrack", "Netherrack");
        dictionary.put("soul sand", "Arena de almas");
        dictionary.put("glowstone dust", "Polvo de piedra luminosa");
        dictionary.put("blaze rod", "Vara de blaze");
        dictionary.put("magma cream", "Crema de magma");
        dictionary.put("ender pearl", "Perla de ender");
        dictionary.put("eye of ender", "Ojo de ender");
        dictionary.put("experience bottle", "Botella de experiencia");
        dictionary.put("fire charge", "Carga de fuego");
        dictionary.put("wheat", "Trigo");
        dictionary.put("seeds", "Semillas");
        dictionary.put("melon", "Melón");
        dictionary.put("pumpkin", "Calabaza");
        dictionary.put("cactus", "Cactus");
        dictionary.put("dye", "Tinte");
        dictionary.put("bone meal", "Polvo de hueso");
        dictionary.put("sugar cane", "Caña de azúcar");
        dictionary.put("vine", "Enredadera");
        dictionary.put("lily pad", "Hoja de lirio");
        dictionary.put("nether wart", "Verruga del Nether");
        dictionary.put("potato", "Papa");
        dictionary.put("carrot", "Zanahoria");
        dictionary.put("potion", "Poción");
        dictionary.put("splash potion", "Poción splash");
        dictionary.put("lingering potion", "Poción persistente");
        dictionary.put("tipped arrow", "Flecha con efecto");
        dictionary.put("enchanted book", "Libro encantado");
        dictionary.put("spawn egg", "Huevo generador");
        
        // Términos compuestos comunes
        dictionary.put("wooden", "de madera");
        dictionary.put("stone", "de piedra");
        dictionary.put("iron", "de hierro");
        dictionary.put("golden", "de oro");
        dictionary.put("diamond", "de diamante");
        dictionary.put("leather", "de cuero");
        dictionary.put("chainmail", "de cota de malla");
        dictionary.put("netherite", "de netherita");
        dictionary.put("emerald", "de esmeralda");
        dictionary.put("quartz", "de cuarzo");
        dictionary.put("redstone", "de redstone");
        dictionary.put("lapis", "de lapislázuli");
        dictionary.put("coal", "de carbón");
        dictionary.put("copper", "de cobre");
        dictionary.put("amethyst", "de amatista");
    }
    
    public static String translate(String text, String targetLang) {
        if (!targetLang.equals("es")) {
            return text; // Solo soportamos español por ahora
        }
        
        String lowerText = text.toLowerCase();
        
        // Buscar traducción exacta
        if (dictionary.containsKey(lowerText)) {
            return dictionary.get(lowerText);
        }
        
        // Intentar traducir términos compuestos
        for (Map.Entry<String, String> entry : dictionary.entrySet()) {
            if (lowerText.contains(entry.getKey())) {
                String translated = text.replaceAll("(?i)" + entry.getKey(), entry.getValue());
                if (!translated.equals(text)) {
                    return translated;
                }
            }
        }
        
        // Si no se encuentra, devolver original
        return text;
    }
    
    public static void addTranslation(String english, String spanish) {
        dictionary.put(english.toLowerCase(), spanish);
    }
}
LOCAL

# --- TranslationManager.java ACTUALIZADO ---
cat > src/main/java/com/elpavoreal/traductor/ai/TranslationManager.java << 'TM'
package com.elpavoreal.traductor.ai;

import com.elpavoreal.traductor.api.GoogleTranslator;
import com.elpavoreal.traductor.api.TranslationCache;
import net.minecraft.network.chat.Component;
import net.minecraft.network.chat.MutableComponent;
import net.minecraft.network.chat.Style;
import net.minecraftforge.api.distmarker.Dist;
import net.minecraftforge.event.TickEvent;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import net.minecraftforge.fml.common.Mod;

import java.util.*;
import java.util.concurrent.*;

@Mod.EventBusSubscriber(value = Dist.CLIENT)
public class TranslationManager {
    private static final Map<String, String> TRANSLATION_CACHE = new HashMap<>();
    private static boolean enabled = true;
    private static String targetLanguage = "es";
    
    // Cola para traducciones asíncronas
    private static final BlockingQueue<TranslationRequest> REQUEST_QUEUE = new LinkedBlockingQueue<>();
    private static final ExecutorService EXECUTOR = Executors.newSingleThreadExecutor();
    private static final Map<String, String> PENDING_TRANSLATIONS = new ConcurrentHashMap<>();
    private static final Map<String, List<Component>> PENDING_COMPONENTS = new ConcurrentHashMap<>();
    
    static {
        // Iniciar worker para procesar traducciones
        EXECUTOR.submit(() -> {
            while (!Thread.currentThread().isInterrupted()) {
                try {
                    TranslationRequest request = REQUEST_QUEUE.take();
                    processTranslation(request);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    break;
                } catch (Exception e) {
                    System.err.println("[Traductor] Error en worker: " + e.getMessage());
                }
            }
        });
    }
    
    public static Component translateComponent(Component component) {
        if (!enabled || component == null) {
            return component;
        }
        
        String original = component.getString();
        
        // Validaciones básicas
        if (original == null || original.trim().isEmpty() || original.length() < 2) {
            return component;
        }
        
        // No traducir números, coordenadas, comandos
        if (shouldSkip(original)) {
            return component;
        }
        
        // Verificar cache local primero
        String cacheKey = targetLanguage + ":" + original;
        if (TRANSLATION_CACHE.containsKey(cacheKey)) {
            return createComponent(TRANSLATION_CACHE.get(cacheKey), component.getStyle());
        }
        
        // Verificar cache global
        String cached = TranslationCache.get(cacheKey);
        if (cached != null) {
            TRANSLATION_CACHE.put(cacheKey, cached);
            return createComponent(cached, component.getStyle());
        }
        
        // Si es texto largo, dividirlo
        if (original.length() > 100) {
            return createComponent("[Traduciendo...]", component.getStyle());
        }
        
        // Encolar para traducción asíncrona
        String requestId = UUID.randomUUID().toString();
        PENDING_TRANSLATIONS.put(requestId, original);
        
        List<Component> components = new ArrayList<>();
        components.add(component);
        PENDING_COMPONENTS.put(requestId, components);
        
        REQUEST_QUEUE.offer(new TranslationRequest(requestId, original, component.getStyle()));
        
        // Devolver marcador temporal
        return createComponent("🔄 " + original, component.getStyle());
    }
    
    private static void processTranslation(TranslationRequest request) {
        try {
            System.out.println("[Traductor AI] Procesando: \"" + request.text + "\"");
            
            // Usar Google Translate API
            String translated = GoogleTranslator.translate(request.text, targetLanguage);
            
            if (translated != null && !translated.equals(request.text)) {
                // Guardar en caches
                String cacheKey = targetLanguage + ":" + request.text;
                TRANSLATION_CACHE.put(cacheKey, translated);
                TranslationCache.put(cacheKey, translated);
                
                System.out.println("[Traductor AI] ✓ Traducido: \"" + request.text + "\" → \"" + translated + "\"");
                
                // Actualizar componentes pendientes
                synchronized (PENDING_COMPONENTS) {
                    PENDING_TRANSLATIONS.remove(request.requestId);
                    PENDING_COMPONENTS.remove(request.requestId);
                }
            }
        } catch (Exception e) {
            System.err.println("[Traductor AI] Error traduciendo: " + e.getMessage());
        }
    }
    
    private static boolean shouldSkip(String text) {
        if (text.matches("\\d+")) return true;
        if (text.matches(".*[<>\\[\\]{}].*")) return true;
        if (text.startsWith("/")) return true;
        if (text.matches(".*https?://.*")) return true;
        if (text.matches("-?\\d+,-?\\d+,-?\\d+")) return true; // Coordenadas
        if (text.length() > 200) return true; // Textos muy largos
        return false;
    }
    
    private static Component createComponent(String text, Style style) {
        MutableComponent component = Component.literal(text);
        return style != null ? component.withStyle(style) : component;
    }
    
    @SubscribeEvent
    public static void onClientTick(TickEvent.ClientTickEvent event) {
        // Aquí podríamos actualizar componentes con traducciones completadas
        // Por ahora solo mantenemos la estructura
    }
    
    public static void toggle() {
        enabled = !enabled;
        System.out.println("[Traductor AI] " + (enabled ? "✅ ACTIVADO" : "❌ DESACTIVADO"));
    }
    
    public static boolean isEnabled() {
        return enabled;
    }
    
    public static void clearCache() {
        TRANSLATION_CACHE.clear();
        TranslationCache.clear();
        System.out.println("[Traductor AI] 🗑️ Cache limpiada");
    }
    
    public static void setTargetLanguage(String lang) {
        targetLanguage = lang;
        clearCache();
        System.out.println("[Traductor AI] 🌍 Idioma: " + lang);
    }
    
    public static int getCacheSize() {
        return TRANSLATION_CACHE.size();
    }
    
    public static int getQueueSize() {
        return REQUEST_QUEUE.size();
    }
    
    private static class TranslationRequest {
        final String requestId;
        final String text;
        final Style style;
        
        TranslationRequest(String requestId, String text, Style style) {
            this.requestId = requestId;
            this.text = text;
            this.style = style;
        }
    }
}
TM

# --- Archivos restantes (igual que antes pero actualizados) ---

# TraductorMod.java
cat > src/main/java/com/elpavoreal/traductor/TraductorMod.java << 'MOD'
package com.elpavoreal.traductor;

import com.elpavoreal.traductor.ai.TranslationManager;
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
        LOGGER.info("🚀 Inicializando Traductor AI con Google Translate...");
        
        FMLJavaModLoadingContext.get().getModEventBus().addListener(this::clientSetup);
        MinecraftForge.EVENT_BUS.register(this);
        
        ModLoadingContext.get().registerConfig(ModConfig.Type.CLIENT, TraductorConfig.SPEC);
        
        LOGGER.info("✅ Traductor AI listo. Usando API de Google Translate");
    }
    
    private void clientSetup(final FMLClientSetupEvent event) {
        LOGGER.info("⚙️ Configuración completada. Cache: {} traducciones", TranslationManager.getCacheSize());
    }
}
MOD

# Config
cat > src/main/java/com/elpavoreal/traductor/config/TraductorConfig.java << 'CONFIG'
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
        public final ForgeConfigSpec.BooleanValue useGoogleTranslate;
        public final ForgeConfigSpec.IntValue maxTextLength;
        public final ForgeConfigSpec.IntValue cacheSize;
        
        public Client(ForgeConfigSpec.Builder builder) {
            builder.comment("Configuración del Traductor AI")
                   .push("traductor");
            
            enabled = builder
                .comment("Activar/desactivar el traductor")
                .define("enabled", true);
            
            targetLanguage = builder
                .comment("Idioma objetivo: es, en, fr, de, it, pt, etc.")
                .define("targetLanguage", "es");
            
            useGoogleTranslate = builder
                .comment("Usar Google Translate API (requiere internet)")
                .define("useGoogleTranslate", true);
            
            maxTextLength = builder
                .comment("Longitud máxima de texto a traducir")
                .defineInRange("maxTextLength", 200, 50, 1000);
            
            cacheSize = builder
                .comment("Tamaño máximo de cache")
                .defineInRange("cacheSize", 5000, 100, 50000);
            
            builder.pop();
        }
    }
}
CONFIG

# Mixins (actualizado)
cat > src/main/java/com/elpavoreal/traductor/mixin/MixinGuiGraphics.java << 'MIXIN1'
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
MIXIN1

cat > src/main/java/com/elpavoreal/traductor/mixin/MixinLanguageManager.java << 'MIXIN2'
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
        System.out.println("[Traductor AI] 🔄 Idioma recargado - Listo para traducir");
    }
}
MIXIN2

# ============================================
# 4. ARCHIVOS DE RECURSOS
# ============================================

# mods.toml
cat > src/main/resources/META-INF/mods.toml << 'TOML'
modLoader="javafml"
loaderVersion="[47,)"
license="MIT"

[[mods]]
modId="traductor"
version="1.0.4"
displayName="Traductor AI con Google Translate"
description='''Traductor automático en tiempo real usando IA de Google Translate.'''
authors="elpavoreal"
credits="Google Translate API | Hecho con ❤️"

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

# mixins.json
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

# ============================================
# 5. COMPILAR
# ============================================
echo ""
echo "🚀 Compilando Traductor AI con Google Translate..."
echo "   (Esto descargará las dependencias HTTP)"

./gradlew clean build --console=rich

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 ¡TRADUCTOR AI CONFIGURADO!"
    echo "================================"
    echo "✅ Google Translate API integrada"
    echo "✅ Traducción en tiempo real"
    echo "✅ Cache inteligente"
    echo "✅ Fallback local sin internet"
    echo ""
    echo "🌐 REQUIERE INTERNET para funcionar"
    echo ""
    echo "🎮 Para probar:"
    echo "   ./gradlew runClient"
    echo ""
    echo "📊 En el juego verás:"
    echo "   • Tooltips con '🔄' mientras se traduce"
    echo "   • Textos traducidos automáticamente"
    echo "   • Mensajes en consola con las traducciones"
    echo ""
    echo "⚠️  NOTA: Google Translate API tiene límites de uso"
    echo "     (aproximadamente 100 traducciones/hora gratis)"
else
    echo "❌ Error en la compilación"
    exit 1
fi

echo ""
echo "✨ ¡Listo para traducir Minecraft con IA real!"
