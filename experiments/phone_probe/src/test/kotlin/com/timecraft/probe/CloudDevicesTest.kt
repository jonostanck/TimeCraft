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

    @Test fun readsStringEncodedDeviceDetailsAndTopLevelAddress() {
        val response = """{"code":0,"result":{"list":[
            {"mac":"AA:BB:CC:DD:EE:FF","detail":"{\"auth_key\":\"000102030405060708090a0b0c0d0e0f\"}"}
        ]}}"""
        assertEquals("000102030405060708090a0b0c0d0e0f", CloudDevices.keyFor(response, "aa:bb:cc:dd:ee:ff"))
    }

    @Test fun rejectsConflictingAddressesAndDuplicateMatches() {
        val first = """{"mac":"AA:BB:CC:DD:EE:FF","detail":{"mac":"11:22:33:44:55:66","auth_key":"000102030405060708090a0b0c0d0e0f"}}"""
        val second = """{"detail":{"mac":"AA:BB:CC:DD:EE:FF","auth_key":"000102030405060708090a0b0c0d0e0f"}}"""
        val mac = "AA:BB:CC:DD:EE:FF"
        assertNull(CloudDevices.keyFor("""{"code":0,"result":{"list":[$first]}}""", mac))
        assertNull(CloudDevices.keyFor("""{"code":0,"result":{"list":[$first,$second]}}""", mac))
    }

    @Test fun rejectsInvalidOrRepeatedMacFields() {
        val mac = "AA:BB:CC:DD:EE:FF"
        val invalid = """{"code":0,"result":{"list":[{"mac":"$mac","detail":{"mac":123,"auth_key":"000102030405060708090a0b0c0d0e0f"}}]}}"""
        val repeated = """{"code":0,"result":{"list":[{"detail":{"mac":"11:22:33:44:55:66","mac":"$mac","auth_key":"000102030405060708090a0b0c0d0e0f"}}]}}"""
        val nestedRepeated = """{"code":0,"result":{"list":[{"detail":"{\"mac\":\"11:22:33:44:55:66\",\"mac\":\"$mac\",\"auth_key\":\"000102030405060708090a0b0c0d0e0f\"}"}]}}"""
        assertNull(CloudDevices.keyFor(invalid, mac))
        assertNull(CloudDevices.keyFor(repeated, mac))
        assertNull(CloudDevices.keyFor(nestedRepeated, mac))
    }

    @Test fun rejectsAmbiguityHiddenInsideAnotherStringEncodedDetail() {
        val mac = "AA:BB:CC:DD:EE:FF"
        val valid = """{"detail":{"mac":"$mac","auth_key":"000102030405060708090a0b0c0d0e0f"}}"""
        val ambiguous = """{"detail":"{\"mac\":\"11:22:33:44:55:66\",\"mac\":\"$mac\",\"auth_key\":\"11111111111111111111111111111111\"}"}"""
        assertNull(CloudDevices.keyFor("""{"code":0,"result":{"list":[$valid,$ambiguous]}}""", mac))
        assertNull(CloudDevices.keyFor("""{"code":0,"result":{"list":[$valid,{"detail":[]}]}}""", mac))
    }
}
