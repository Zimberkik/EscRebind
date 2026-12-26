package com.zim.escrebind.mixin;

import com.zim.escrebind.EscRebind;
import com.zim.escrebind.VersionCompat;
import net.minecraft.client.Keyboard;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.gui.screen.option.KeybindsScreen;
import net.minecraft.client.input.KeyInput;
import org.lwjgl.glfw.GLFW;
import org.spongepowered.asm.mixin.Final;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

/**
 * 1.21.11: onKey(long window, int action, KeyInput input).
 * Меню паузы — только по трём быстрым нажатиям Esc подряд.
 */
@Mixin(Keyboard.class)
public abstract class KeyboardMixin {

    @Shadow
    @Final
    private MinecraftClient client;

    @Inject(method = "onKey(JILnet/minecraft/client/input/KeyInput;)V", at = @At("HEAD"), cancellable = true)
    private void escrebind$onKey(long window, int action, KeyInput input, CallbackInfo ci) {
        MinecraftClient mc = this.client;
        if (mc == null) return;

        // В экране настройки управления не мешаем: там Esc = «снять бинд».
        if (mc.currentScreen instanceof KeybindsScreen) {
            EscRebind.resetPresses();
            return;
        }

        int key = input.key();
        boolean press = action == GLFW.GLFW_PRESS;

        // Тумблер мода: только в мире, чтобы не мешать вводу текста в экранах.
        int toggle = EscRebind.toggleKeyCode();
        if (press && toggle > 0 && key == toggle && mc.currentScreen == null) {
            EscRebind.toggle(mc);
            ci.cancel();
            return;
        }

        // Открытый экран рвёт серию, а сам Esc в экранах работает как в ванили.
        if (mc.currentScreen != null) {
            EscRebind.resetPresses();
            return;
        }

        if (!EscRebind.isEnabled()) {
            EscRebind.resetPresses();
            return;
        }

        if (!press) return;

        if (key == GLFW.GLFW_KEY_ESCAPE) {
            if (EscRebind.countEscapePress()) {
                VersionCompat.openMenu(mc);
            }
            ci.cancel();
            return;
        }

        // Любая другая клавиша между нажатиями — серия прервана.
        EscRebind.resetPresses();
    }
}
