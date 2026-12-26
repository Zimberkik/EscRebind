package com.zim.escrebind;

import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.option.KeyBinding;
import net.minecraft.client.util.InputUtil;
import org.lwjgl.glfw.GLFW;

/**
 * Версионные мелочи для Minecraft 1.21.4:
 * категория бинда — строка перевода.
 */
public final class VersionCompat {

    private VersionCompat() {
    }

    public static KeyBinding registerToggleKey() {
        return KeyBindingHelper.registerKeyBinding(new KeyBinding(
                "key.escrebind.toggle",
                InputUtil.Type.KEYSYM,
                GLFW.GLFW_KEY_DELETE,
                "category.escrebind"
        ));
    }

    /** Открыть меню паузы — то, что ваниль делает по одиночному Esc. */
    public static void openMenu(MinecraftClient mc) {
        mc.openGameMenu(false);
    }
}
