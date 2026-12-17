package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class CloudDevicesTest {
    @Test fun selectsOnlyTheRequestedDevice() {
        val response = """{"code":0,"result":{"list":[
            {"detail":{"mac":"11:22:33:44:55:66","auth_key":"11111111111111111111111111111111"}},
            {"detail":{"mac":"AA:BB:CC:DD:EE:FF","auth_key":"000102030405060708090a0b0c0d0e0f"}}
        ]}}"""
        assertEquals("000102030405060708090a0b0c0d0e0f", CloudDevices.keyFor(response, "aa:bb:cc:dd:ee:ff"))
        assertNull(CloudDevices.keyFor(response, "00:00:00:00:00:00"))
    }

    @Test fun rejectsAmbiguousOrInvalidKeys() {
        val device = """{"detail":{"mac":"AA:BB:CC:DD:EE:FF","auth_key":"000102030405060708090a0b0c0d0e0f"}}"""
        val address = "AA:BB:CC:DD:EE:FF"
        assertNull(CloudDevices.keyFor("""{"code":0,"result":{"list":[$device,$device]}}""", address))
        assertNull(CloudDevices.keyFor("""{"code":0,"result":{"list":[{"detail":{"mac":"$address","auth_key":"bad"}}]}}""", address))
    }
}
