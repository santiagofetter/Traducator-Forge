package com.elpavoreal.traductor;

import com.elpavoreal.traductor.core.SimpleTranslator;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.fml.common.Mod;
import net.minecraftforge.fml.event.lifecycle.FMLClientSetupEvent;
import net.minecraftforge.fml.javafmlmod.FMLJavaModLoadingContext;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

@Mod(TraductorMod.MODID)
public class TraductorMod {
    public static final String MODID = "traductor";
    public static final Logger LOGGER = LogManager.getLogger(MODID);
    
    public TraductorMod() {
        LOGGER.info("🚀 Inicializando Traductor AI Simple");
        LOGGER.info("📚 Diccionario: " + SimpleTranslator.getDictionarySize() + " términos");
        
        FMLJavaModLoadingContext.get().getModEventBus().addListener(this::clientSetup);
        MinecraftForge.EVENT_BUS.register(this);
    }
    
    private void clientSetup(final FMLClientSetupEvent event) {
        LOGGER.info("✅ Traductor listo. Pulsa F3+T para recargar");
        LOGGER.info("💡 Comandos: /traductor [toggle|clearcache|add]");
    }
}
