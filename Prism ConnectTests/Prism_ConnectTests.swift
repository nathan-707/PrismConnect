//
//  Prism_ConnectTests.swift
//  Prism ConnectTests
//
//  Created by Nathan Eriksen on 6/14/24.
//

import Foundation
import Testing
#if canImport(Prism_Connect)
@testable import Prism_Connect

struct Prism_ConnectTests {

    private let baseJSONFields = """
        "e1": 1,
        "e2": 0,
        "e3": 1,
        "weather": 0,
        "temp": 72,
        "hour": 9,
        "min": 30,
        "am": false,
        "isDay": false,
        "ignoreAlert": 0,
        "disAB": 0,
        "ver": 8,
        "layout": 1,
        "effect": 0,
        "masterEffect": 1,
        "mode": 0,
        "pending": 0,
        "getTimeInTel": 0,
        "muted": 1,
        "SpecFS": 3,
        "HeadFS": 3,
        "SCFS": 3,
        "FireFS": 3,
        "smallMode": 1,
        "largeMode": 5,
        "cR": 0,
        "cG": 0,
        "cB": 255,
        "tempR": 0,
        "tempG": 0,
        "tempB": 255,
        "park": 0,
        "telIn": 180000,
        "city": 0,
        "onT": 7,
        "offT": 22,
        "autoOff": 0,
        "semi": 1,
        "br": 1.0,
        "aBr": 0,
        "sTi": 0,
        "sTon": 0
        """

    /// Legacy iOS app shape (without `dWD`) must still decode payloads from new firmware.
    private struct LegacyClockSettings: Codable {
        var e1: Int
        var aBr: Int
        var br: Float
        var ver: Int
    }

    @Test func legacyFirmwarePayloadDecodesWithoutDWD() throws {
        let data = Data("{\(baseJSONFields)}".utf8)
        let decoded = try JSONDecoder().decode(ClockSettings.self, from: data)
        #expect(decoded.dWD == nil)
        #expect(decoded.aBr == 0)
        #expect(decoded.ver == 8)
    }

    @Test func newFirmwarePayloadDecodesDWDValues() throws {
        for expected in [0, 1] {
            let data = Data("{\(baseJSONFields), \"dWD\": \(expected)}".utf8)
            let decoded = try JSONDecoder().decode(ClockSettings.self, from: data)
            #expect(decoded.dWD == expected)
        }
    }

    @Test func legacyAppIgnoresNewDWDField() throws {
        let data = Data("{\(baseJSONFields), \"dWD\": 1}".utf8)
        let decoded = try JSONDecoder().decode(LegacyClockSettings.self, from: data)
        #expect(decoded.e1 == 1)
        #expect(decoded.aBr == 0)
        #expect(decoded.br == 1.0)
        #expect(decoded.ver == 8)
    }

    @Test func syncStateHidesFeatureOnLegacyFirmware() {
        let manager = ClockSessionManager()
        let data = Data("{\(baseJSONFields)}".utf8)
        let legacy = try! JSONDecoder().decode(ClockSettings.self, from: data)

        manager.syncState(update: legacy)
        #expect(manager.supportsDimWhenDark == false)
        #expect(manager.dimWhenDark == false)

        let newData = Data("{\(baseJSONFields), \"dWD\": 1}".utf8)
        let updated = try! JSONDecoder().decode(ClockSettings.self, from: newData)
        manager.syncState(update: updated)
        #expect(manager.supportsDimWhenDark == true)
        #expect(manager.dimWhenDark == true)
    }
}
#endif
