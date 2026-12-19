package com.timecraft.probe

import org.junit.Assert.*
import org.junit.Test

class XiaomiSetupTest {
    @Test fun changingBandOrRegionClearsRetrievedKey() {
        val setup = XiaomiSetup()
        setup.select("AA:BB:CC:DD:EE:FF", "Band 10", "de")
        val target = setup.begin()!!
        assertTrue(setup.complete(target, "0123456789abcdef0123456789abcdef"))
        assertTrue(setup.hasKey())
        setup.select("AA:BB:CC:DD:EE:FF", "Band 10", "us")
        assertFalse(setup.hasKey())
    }

    @Test fun unsuccessfulStartKeepsKeyButOpeningANewLoginClearsIt() {
        val setup = XiaomiSetup()
        setup.select("AA:BB:CC:DD:EE:FF", "Band 10", "de")
        val first = setup.begin()!!
        assertTrue(setup.complete(first, "0123456789abcdef0123456789abcdef"))
        val denied = setup.begin()!!
        setup.fail(denied)
        assertTrue(setup.hasKey())
        val started = setup.begin()!!
        setup.loginStarted(started)
        setup.fail(started)
        assertFalse(setup.hasKey())
    }

    @Test fun refusesConcurrentLookupsAndStaleResults() {
        val setup = XiaomiSetup()
        setup.select("AA:BB:CC:DD:EE:FF", "Band 10", "de")
        val first = setup.begin()!!
        assertNull(setup.begin())
        setup.cancel()
        setup.select("11:22:33:44:55:66", "Band 10", "de")
        val second = setup.begin()!!
        assertFalse(setup.complete(first, "0123456789abcdef0123456789abcdef"))
        assertTrue(setup.complete(second, "0123456789abcdef0123456789abcdef"))
        assertTrue(setup.hasKey())
    }
}
