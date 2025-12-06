package com.elpavoreal.traductor.mixin;

import com.elpavoreal.traductor.core.SimpleTranslator;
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
        if (components == null || components.isEmpty()) {
            return components;
        }
        
        List<Component> translated = new ArrayList<>();
        for (Component component : components) {
            translated.add(SimpleTranslator.translate(component));
        }
        
        return translated;
    }
}
