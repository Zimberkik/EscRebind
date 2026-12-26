package com.zim.escrebind;

import com.zim.escrebind.mixin.KeyBindingAccessor;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.option.KeyBinding;
import net.minecraft.client.util.InputUtil;
import net.minecraft.text.Text;

/**
 * Состояние мода: включён/выключен и счётчик нажатий Esc.
 */
public final class EscRebind {

    public static final String MOD_ID = "escrebind";

    /** Сколько раз надо нажать Esc, чтобы открылось меню паузы. */
    private static final int PRESSES_TO_OPEN = 3;

    /**
     * Максимальная пауза между соседними нажатиями серии, мс.
     * Серия — это три быстрых нажатия подряд: не успел — счёт сбрасывается.
     */
    private static final long PRESS_WINDOW_MS = 400L;

    private static KeyBinding toggleKey;
    private static boolean enabled = true;
    private static int presses;
    private static long lastPressMs;

    private EscRebind() {
    }

    public static void setToggleKey(KeyBinding key) {
        toggleKey = key;
    }

    /** Код клавиши включения/выключения из настроек, -1 если бинд снят. */
    public static int toggleKeyCode() {
        KeyBinding key = toggleKey;
        if (key == null) return -1;
        InputUtil.Key bound = ((KeyBindingAccessor) key).escrebind$boundKey();
        if (bound == null) return -1;
        return bound.getCode();
    }

    public static boolean isEnabled() {
        return enabled;
    }

    public static void toggle(MinecraftClient mc) {
        enabled = !enabled;
        resetPresses();
        if (mc.inGameHud != null) {
            mc.inGameHud.setOverlayMessage(
                    Text.translatable(enabled ? "escrebind.on" : "escrebind.off"), false);
        }
    }

    /** Обнулить серию: любая другая клавиша, открытый экран, смена состояния. */
    public static void resetPresses() {
        presses = 0;
        lastPressMs = 0L;
    }

    /** Считает нажатие Esc. true — это было третье нажатие подряд. */
    public static boolean countEscapePress() {
        long now = System.currentTimeMillis();
        if (lastPressMs == 0L || now - lastPressMs > PRESS_WINDOW_MS) {
            presses = 0;
        }
        lastPressMs = now;
        presses++;
        if (presses >= PRESSES_TO_OPEN) {
            resetPresses();
            return true;
        }
        return false;
    }
}
