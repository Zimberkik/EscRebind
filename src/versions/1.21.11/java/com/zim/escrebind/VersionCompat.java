package com.zim.escrebind;

import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.option.KeyBinding;
import net.minecraft.client.util.InputUtil;
import net.minecraft.util.Identifier;
import org.lwjgl.glfw.GLFW;

/**
 * Версионные мелочи для Minecraft 1.21.11:
 * категория бинда — объект KeyBinding.Category.
 */
public final class VersionCompat {

    private static final KeyBinding.Category CATEGORY =
            KeyBinding.Category.create(Identifier.of("escrebind", "main"));

    private VersionCompat() {
    }

    public static KeyBinding registerToggleKey() {
        return KeyBindingHelper.registerKeyBinding(new KeyBinding(
                "key.escrebind.toggle",
                InputUtil.Type.KEYSYM,
                GLFW.GLFW_KEY_DELETE,
                CATEGORY
        ));
    }

    /** Открыть меню паузы — то, что ваниль делает по одиночному Esc. */
    public static void openMenu(MinecraftClient mc) {
        mc.openGameMenu(false);
    }
}
