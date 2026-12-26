package com.zim.escrebind;

import net.fabricmc.api.ClientModInitializer;

public class EscRebindClient implements ClientModInitializer {

    @Override
    public void onInitializeClient() {
        EscRebind.setToggleKey(VersionCompat.registerToggleKey());
    }
}
