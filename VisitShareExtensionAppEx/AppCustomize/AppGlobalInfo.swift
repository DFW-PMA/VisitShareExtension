//
//  AppGlobalInfo.swift
//  <<< App 'dependent' >>>
//
//  AppGlobalInfo.swift - v1.8601...
//  Updated by        Daryl Cox on 12/18/2026. (Documentation updates in the source...)
//  Updated by Claude/Daryl Cox on 12/17/2026. (Requires "-DINSTANTIATE_VV_AUTOMATION" -> Added 'bInstantiateVVAutomation' for the Jenkins 'AutomatedSaturdayReports' URL bridge - Debug builds on SDMM198/DRCMBP6 ONLY)
//  Updated by        Daryl Cox on 12/10/2026. (Added a 2nd iPad device for DFW-PMA for Amazon (her new iPad))
//  Updated by        Daryl Cox on 11/19/2026. (Added an iPad device for DFW-PMA for Amazon)
//  Updated by        Daryl Cox on 11/13/2026. (Added an iPhone Duo <Simulator> device for DFW-PMA)
//  Updated by        Daryl Cox on 11/12/2026. (Added 'isThisAKnownDevice(sCurrentMethodDisp:String)' method to the struct AppGlobalInfoKnownDevices).
//  Updated by Claude/Daryl Cox on 11/11/2026. (Added 'AppGlobalInfoKnownDevices' - the list of the developer's known devices by 'sGlobalDeviceUniqueId' - moved here from AppMemoryMonitorOverlay.swift, where it was 'AppMemoryMonitorOverlayDevices').
//  Updated by        Daryl Cox on 10/07/2026. (Added ENABLE_APP_GLOBALINFO_FOR_PARSECORE_DATA).
//  Updated by Claude/Daryl Cox on 10/02/2026. (Requires "-DINSTANTIATE_APP_IPHONEDUOHINGE" -> Re-applied the iPhone Duo fold/hinge state additions - 'AppGlobalFoldHingeStatus' enum, 'eGlobalFoldHingeStatus'/'dblGlobalFoldHingeAngleDegrees'/'bGlobalDeviceIsFoldable' vars, 'setFoldHingeState()' - originally written 09/29/2026 on JMABigTestReview's 'Prep4iPhoneDuo' branch, then lost when a later cross-app sync replaced this file with a copy that never had them).
//  Updated by Claude/Daryl Cox on 10/01/2026. (Added 'sAppBuildUUID' - the running binary's Mach-O LC_UUID, via 'getAppBuildUUID()' - captured at init and logged by displayUIDeviceInformation()).
//  Updated by Claude/Daryl Cox on 09/15/2026. (Added 'parseCoreCredentialsProvider' closure hook plus AppGlobalInfoConfig-mirrored Parse default credentials & 'bAppExpectsParseCoreCredentialsProvider' guard-rail logging — 'initializeParseCore()' now prefers a runtime-registered override over the hardcoded defaults).
//  Updated by Claude/Daryl Cox on 09/09/2026. (Added bGlobalDeviceHWSupportsOnDeviceAI — 3rd on-device-AI flag, distinguishes hardware ineligibility from OS-too-old).
//  Updated by Claude/Daryl Cox on 09/09/2026. (Added bGlobalDeviceOSSupportsOnDeviceAI / bGlobalDeviceHasOnDeviceAI on-device-AI detection flags).
//  Updated by        Daryl Cox on 08/27/2026. (Added ENABLE_DRC_BUILD_DISTRIBUTION).
//  Updated by        Daryl Cox on 08/20/2026. (Added ENABLE_APP_DELEGATE_EXTENSIONS).
//  Updated by Claude/Daryl Cox on 08/04/2026. (Added 'sGlobalInfoAppExceptionRawFilespec'/'sGlobalInfoAppTrapRawFilespec' mirror constants for the new main.m raw crash-capture files).
//  Updated by        Daryl Cox on 07/15/2026. (Added 'bGlobalInfoInitHasRun').
//  Updated by        Daryl Cox on 07/14/2026. (Added ENABLE_APP_GLOBALINFO_FOR_PARSECORE).
//  Updated by        Daryl Cox on 06/09/2026. (Added INSTANTIATE_VV_SCREENCAPTURE_OVERLAY).
//  Updated by        Daryl Cox on 05/26/2026. (Added various fields for DivorcePack (Claude) additions).
//  Updated by        Daryl Cox on 05/11/2026. (Added INSTANTIATE_APP_PARSECOREBKGDDATAREPO6).
//  Updated by        Daryl Cox on 04/27/2026. (Added UIScene.willDeactivateNotification message capture).
//  Updated by        Daryl Cox on 04/14/2026. (Added GCD DispatchSource memory pressure monitoring and 'setupMemoryPressureMonitoring()'; added 'sGlobalInfoAppMemPressureWarning/CriticalMarkerFilespec' constants).
//  Updated by        Daryl Cox on 04/10/2026. (Added ProcessInfo.processInfo call to set 'isiOSAppOnMac' for 'Mac (Designed for iPad)' execution).
//  Updated by        Daryl Cox on 04/07/2026. (Added ENABLE_APP_ALARM_CAPABILITY and ENABLE_APP_LEGACY_CORELOC2).
//  Updated by        Daryl Cox on 04/02/2026. (Added INSTANTIATE_APP_PARSECOREBKGDDATAREPO5).
//  Updated by        Daryl Cox on 03/16/2026. (Added INSTANTIATE_APP_PFADMINSDATAMODEL).
//  Updated by        Daryl Cox on 03/13/2026. (Added App 'Global' Memory Overlay).
//  Updated by        Daryl Cox on 02/23/2026. (Auto-sync background trigger added)
//  Updated by        Daryl Cox on 02/23/2026.
//  Updated by        Daryl Cox on 02/22/2026.
//  Updated by        Daryl Cox on 02/18/2026.
//  Updated by        Daryl Cox on 02/11/2026.
//  Created by        Daryl Cox on 06/19/2025.
//  Copyright © JustMacApps 2023-2026. All rights reserved.
//

import Foundation
import MachO
import SwiftUI

#if os(macOS)
import IOKit
#endif
#if os(iOS)
import UIKit
#endif

// <<CHICKEN-TRACKS>> ParseCore import added (centralized ParseCore init, see 'ensureParseCoreIsInitialized()' / 'initializeParseCore()' below).

#if ENABLE_APP_GLOBALINFO_FOR_PARSECORE
import ParseCore
#endif

// <<CHICKEN-TRACKS>> On-device AI detection (SystemLanguageModel) — gated by canImport only, no
// per-app ENABLE_* flag (unlike ParseCore above), since @available(iOS 26.0, macOS 26.0, *) guards
// on actual usage already keep this safe to compile at any deployment target across the app fleet
// (confirmed down to VV's iOS 17.0 base) as long as the build toolchain's SDK is new enough for the
// framework to exist at all (canImport). Architecture agreed 09/09/2026 — see
// bGlobalDeviceOSSupportsOnDeviceAI / bGlobalDeviceHasOnDeviceAI below.

#if canImport(FoundationModels)
import FoundationModels
#endif

// <<CHICKEN-TRACKS>> (11/11/2026) 'AppGlobalInfoKnownDevices' - the developer's KNOWN devices. Moved here from AppMemoryMonitorOverlay.swift (where it was
//                    'AppMemoryMonitorOverlayDevices', created 11/10/2026) so EVERY App can ask "is this one of my devices, and which?" - AppGlobalInfo is the one
//                    module all Apps share. Used by the memory overlay (it is a developer diagnostic, only INSTALLED on a known device even with
//                    -D INSTANTIATE_APP_GLOBALMEMORYOVERLAY compiled in). Each device is identified by 'AppGlobalInfo.sGlobalDeviceUniqueId'
//                    (iOS = identifierForVendor, macOS = hardware UUID). To add a device: open the 'Device Information' section in DevToolsPack on that
//                    device, copy its 'Unique Device ID', and add a line below.
//                    No @JmEntityInfo on purpose: this file does not import JmEntityInfo, and the struct does no logging (nothing uses a ClassInfo).

struct AppGlobalInfoKnownDevices
{

    // Known device(s) - 'unique device id' : 'who it is' (the name is only for humans / the log)...

    static let dictKnownDevices:[String:String] =
    [
        // Search a log for the string => sGlobalDeviceIdForVendor

        "8BAF9881-AD0A-5F0B-BBA1-051FC3F8BC53" : "Daryl's DRCMBP6 (xxxPack)",
        "F7A5D468-32E6-4088-8109-FCEF82340F08" : "Daryl's iPad Pro 11-inch M4 (xxxPack)",
    //  "9D37A158-829B-4E6A-A1FA-B842F7E3CE51" : "Daryl's iPhone 14 Pro Max (xxxPack)",

        // <<CHICKEN-TRACKS>> (11/10/2026) On iOS 'identifierForVendor' is per VENDOR (bundle-ID prefix), not per device - the same iPad reports a
        //                    DIFFERENT id to the DFW-PMA suite (VMA, VV...) than to the JustMacApps apps. Add one line per vendor per iOS device.
        //                    (macOS uses the hardware UUID, identical for every app, so a Mac needs only one line.)

        "E5B704EA-A552-4BEF-81FA-A8F21739E4AE" : "Daryl's iPad Pro 11-inch M4 (DFW-PMA vendor - VMA)",
        "BE875C41-DDF1-4246-ACA5-A5B93BEC2334" : "Daryl's iPhone 14 Pro Max (DFW-PMA vendor - VMA)",
        "EC5EB8D3-21CC-4A27-89F8-5DEEA4CCBC6A" : "Daryl's iPhone Duo <Simulator> <DFW-PMA vendor - VMA)",
        
        "268BED6C-17AC-415D-B973-789F814E08BB" : "Tony's iPad Pro M4 26.2 (Tony's iMac) (DFW-PMA vendor - VV)",
        "8B8A323D-D83D-43FB-9F30-1867E67D4F1F" : "Tony's iPhone (DFW-PMA vendor - VV)",

        "43A6FD87-E053-4C8F-955D-1F95FCDF0F93" : "Amazon's (slow) iPad (DFW-PMA vendor - VV)",
        "02492526-8E29-4BC3-905C-85C53F95EAA3" : "Amazon's (new)  iPad (DFW-PMA vendor - VV)",
    ]

    // Returns the known device's name if THIS device is on the list, otherwise nil...

    static func getKnownDeviceName()->String?
    {
        let sUniqueDeviceId:String = AppGlobalInfo.appGlobalInfo.sGlobalDeviceUniqueId.uppercased()

        return dictKnownDevices[sUniqueDeviceId]
    }

    static func isKnownDevice()->Bool
    {
        return (getKnownDeviceName() != nil)
    }

    static func isThisAKnownDevice(sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'isThisAKnownDevice()':")->Bool
    {
    //  let sCurrMethodDisp:String = #JmCurrentMethodInfo

        if let sDeviceName:String = AppGlobalInfoKnownDevices.getKnownDeviceName()
        {
            appLogMsg("\(sCurrMethodDisp) <AppMemory> Device is on the 'known' device list as [\(sDeviceName)] - returning 'true'...")
            return true
        }

        appLogMsg("\(sCurrMethodDisp) <AppMemory> Device 'sGlobalDeviceUniqueId' of [\(AppGlobalInfo.appGlobalInfo.sGlobalDeviceUniqueId)] is NOT on the 'known' device list - returning 'false'...")
        return false
    }

}   // End of struct AppGlobalInfoKnownDevices.

// MARK: Global functions at module level (outside the class)...

@inlinable
public func appLogMsg(_ sMessage:String) 
{

#if USE_APP_LOGGING_BY_VISITOR
    appLogMsgWithVisitor(sMessage)
#else
    appLogMsgWithoutVisitor(sMessage)
#endif

}   // End of @inlinable public func appLogMsg(_ sMessage:String).

// NOTE: Use this version if the 'jmAppDelegateVisitor' is NOT optional...

#if USE_APP_LOGGING_BY_VISITOR

    // App 'delegate' Visitor:

    // <<CHICKEN-TRACKS>> Swift 6 migration (Section 12, NWSNexRadRadarApp2) — flagged SENDABLE
    // ("nonisolated global shared mutable state"). Marked nonisolated(unsafe) rather than @MainActor
    // because @MainActor-isolating this would transitively isolate appLogMsg()/appLogMsgWithVisitor(),
    // which is called ~1,706 times across 35 of ~45 source files, including non-main-actor contexts
    // (delegate callbacks, completion handlers) — that cascade is the real risk, not this declaration.
    // Set exactly once at startup via setJmAppDelegateVisitorInstance(); read-only after that.

           public nonisolated(unsafe) var jmAppGlobalInfoDelegateVisitor:JmAppDelegateVisitor? 
                                                                           = nil
                                                                           // 'jmAppDelegateVisitor' MUST remain declared this way
                                                                           // as having it reference the 'shared' instance of 
                                                                           // JmAppDelegateVisitor causes a circular reference
                                                                           // between the 'init()' methods of the 2 classes...

    // App <global> Message(s) 'stack' cached before XCGLogger is available:

    // <<CHICKEN-TRACKS>> Swift 6 migration (Section 12, NWSNexRadRadarApp2) — flagged SENDABLE, same
    // reasoning as 'jmAppGlobalInfoDelegateVisitor' above. This is a boot-time-only "cart and horse"
    // cache valve: messages append here only before the XCGLogger/Visitor route is up; once
    // setJmAppDelegateVisitorInstance() drains it into the real log, it is never touched again.
    //
    // <<CHICKEN-TRACKS>> Swift 6 follow-up (2026-07-16, VV) — the "never touched again" assumption
    // above holds only for single-threaded boot sequences. VV's ObjC-driven launch has at least one
    // extra thread (a GCD worker, likely XCGLogger's own async log-destination queue spinning up
    // mid-cascade) concurrently calling appLogMsgWithVisitor() during this same pre-visitor boot
    // window. Two threads appending to this array at once — or one appending while
    // setJmAppDelegateVisitorInstance() drains/reads it — corrupts the buffer mid-reallocation:
    // EXC_BAD_ACCESS inside Array.append(), even though the array inspects as perfectly valid right
    // up to the crash. nonisolated(unsafe) only promised the compiler this was single-threaded; it
    // wasn't. lockPreXCGLoggerMessages below makes every access to the array (append AND drain-read)
    // mutually exclusive for real, rather than just satisfying the compiler. @usableFromInline
    // (not private) because appLogMsgViaGlobalCache() above is @inlinable and needs to reference it.

    @usableFromInline nonisolated(unsafe) let lockPreXCGLoggerMessages = NSLock()

           public nonisolated(unsafe) var listAppGlobalInfoPreXCGLoggerMessages:[String]
                                                                           = [String]()

@inlinable
public func appLogMsgViaGlobalCache(_ sMessage:String)
{

    lockPreXCGLoggerMessages.lock()
    listAppGlobalInfoPreXCGLoggerMessages.append(sMessage)
    lockPreXCGLoggerMessages.unlock()

}   // End of @inlinable public func appLogMsg(_ sMessage:String).
#endif

//@inlinable - NOTE: This method can NOT be marked @inlinable - problems with 'jmAppDelegateVisitor'...

public func appLogMsgWithVisitor(_ sMessage:String)
{

#if USE_APP_LOGGING_BY_VISITOR
    if (jmAppGlobalInfoDelegateVisitor                                        != nil &&
        jmAppGlobalInfoDelegateVisitor?.bAppDelegateVisitorLogFilespecIsUsable == true)
    {
        jmAppGlobalInfoDelegateVisitor?.xcgLogMsg(sMessage)
    }
    else
    {
        appLogMsgWithoutVisitor(sMessage)

        lockPreXCGLoggerMessages.lock()
        listAppGlobalInfoPreXCGLoggerMessages.append(sMessage)
        lockPreXCGLoggerMessages.unlock()
    }
#else
    appLogMsgWithoutVisitor(sMessage)
#endif
    
    // Exit:
    
    return
    
}   // End of @inlinable public func appLogMsgWithVisitor(_ sMessage:String).

@inlinable
public func appLogMsgWithoutVisitor(_ sMessage:String)
{

    let dtFormatterDateStamp        = DateFormatter()
    dtFormatterDateStamp.locale     = Locale(identifier: "en_US")
    dtFormatterDateStamp.timeZone   = TimeZone.current
    dtFormatterDateStamp.dateFormat = "yyyy-MM-dd hh:mm:ss.SSS"

    let dateStampNow                = Date.now
    let sDateStamp                  = "\(dtFormatterDateStamp.string(from: dateStampNow)) >> "

    print("\(sDateStamp)\(sMessage)")

    // Exit:
    
    return
    
}   // End of @inlinable public func appLogMsgWithoutVisitor(_ sMessage:String).

// MARK: Global enum(s) and environment value(s)...

// App 'global' Device TYPE:

enum AppGlobalDeviceType:Int, CaseIterable
{
    
    case appGlobalDeviceUndefined  = 0
    case appGlobalDeviceMac        = 1
    case appGlobalDeviceIPad       = 2
    case appGlobalDeviceIPhone     = 3
    case appGlobalDeviceAppleWatch = 4
    
}   // End of AppGlobalDeviceType:Int, CaseIterable.

// App 'global' Auth (Authentication) TYPE:

enum AppGlobalAuthType:Int, CaseIterable
{
    
    case appGlobalAuthTypeUndefined = 0
    case appGlobalAuthTypeUser      = 1
    case appGlobalAuthTypePatient   = 2
    case appGlobalAuthTypeTherapist = 3
    case appGlobalAuthTypeOffice    = 4
    case appGlobalAuthTypeDev       = 5
    
}   // End of AppGlobalAuthType:Int, CaseIterable.

// App 'global' Fold/Hinge STATUS (iPhone Duo and any future foldable hardware):

// <<CHICKEN-TRACKS>> (2026-09-29, iPhone Duo prep, discussed/agreed with Daryl before coding; re-applied
// 2026-10-02 after a cross-app sync dropped it) — this enum is OUR OWN stable vocabulary, deliberately NOT a
// typealias/re-export of whatever the OS SDK calls its hinge status type. Only the (separate)
// 'AppFoldStateObservable.swift' file touches the real iOS 27.1 SDK hinge API directly and translates INTO
// this enum at the boundary - so 'AppGlobalInfo.swift' itself stays buildable on every project's CURRENT
// Xcode/SDK, unchanged, with zero availability guards, exactly like every other property in this file. Do not
// add a case that mirrors an SDK type's raw name - keep this our own, small, and stable.

enum AppGlobalFoldHingeStatus:Int, CaseIterable
{

    case appGlobalFoldHingeStatusUndefined     = 0     // Not yet reported - true for the entire life of
                                                       // the process on any non-foldable device, which
                                                       // is the expected value on nearly every app's
                                                       // hardware today...
    case appGlobalFoldHingeStatusClosed        = 1     // Folded flat, closed...
    case appGlobalFoldHingeStatusPartiallyOpen = 2     // Mid-fold - the 'division' reserved region is active...
    case appGlobalFoldHingeStatusFullyOpen     = 3     // Fully unfolded, flat open...

}   // End of AppGlobalFoldHingeStatus:Int, CaseIterable.

// App 'global' Device TYPE Environment 'key':

struct AppGlobalDeviceTypeEnvironmentKey:EnvironmentKey
{

    static let defaultValue:AppGlobalDeviceType = AppGlobalDeviceType.appGlobalDeviceUndefined

}   // End of struct AppGlobalDeviceTypeEnvironmentKey:EnvironmentKey.

// Extend EnvironmentValues to include AppGlobalDeviceType:

extension EnvironmentValues 
{

    var appGlobalDeviceType:AppGlobalDeviceType 
    {
        get { self[AppGlobalDeviceTypeEnvironmentKey.self] }
        set { self[AppGlobalDeviceTypeEnvironmentKey.self] = newValue }
    }

}   // End of extension EnvironmentValues.

// App 'global' Auth(Authentication) TYPE Environment 'key':

struct AppGlobalAuthTypeEnvironmentKey:EnvironmentKey
{

    static let defaultValue:AppGlobalAuthType = AppGlobalAuthType.appGlobalAuthTypeUndefined

}   // End of struct AppGlobalAuthTypeEnvironmentKey:EnvironmentKey.

// Extend EnvironmentValues to include AppGlobalAuthType:

extension EnvironmentValues 
{

    var appGlobalAuthType:AppGlobalAuthType 
    {
        get { self[AppGlobalAuthTypeEnvironmentKey.self] }
        set { self[AppGlobalAuthTypeEnvironmentKey.self] = newValue }
    }

}   // End of extension EnvironmentValues.

// MARK: App 'global' information...

@objcMembers
@objc(AppGlobalInfo)
public class AppGlobalInfo:NSObject
{
    
    // <<CHICKEN-TRACKS>> Swift 6 migration (Section 12, NWSNexRadRadarApp2) — flagged SENDABLE
    // ("nonisolated global shared mutable state"). Changed 'var' -> 'let': confirmed via grep that
    // this is never reassigned anywhere in the codebase (classic lazy-singleton write-once pattern),
    // so 'let' is the semantically honest fix, not a workaround. Only ~14 call sites reference this
    // singleton directly, so this is a low-blast-radius change.
    // <<CHICKEN-TRACKS>> Swift 6 migration follow-up — 'let' alone wasn't sufficient; the compiler
    // separately flags AppGlobalInfo itself as non-Sendable ("may have shared mutable state"), since
    // the class has internal 'var' properties. Added nonisolated(unsafe) rather than @MainActor to
    // avoid isolating the whole class (and by extension every one of AppGlobalInfo's ~18 consuming
    // files) — same reasoning as the boot-cache globals above: trusted, low-call-site singleton.
    //  struct ClassSingleton
    //  {
    //      nonisolated(unsafe) static let appGlobalInfo:AppGlobalInfo       = AppGlobalInfo()
    //  }

        nonisolated(unsafe) static let appGlobalInfo:AppGlobalInfo       = AppGlobalInfo()

    // Objective-C accessor for singleton (computed property):
    //     - Swift code continues to use: AppGlobalInfo.appGlobalInfo
    //     - Objective-C code uses:       [AppGlobalInfo shared] or AppGlobalInfo.shared...

    @objc public static var shared: AppGlobalInfo
    {
        return appGlobalInfo
    //  return ClassSingleton.appGlobalInfo
    }

    static let sGlobalInfoAppId:String                                   = AppGlobalInfoConfig.sGlobalInfoAppId
    static let sGlobalInfoAppVers:String                                 = AppGlobalInfoConfig.sGlobalInfoAppVers
    static let sGlobalInfoAppDisp:String                                 = AppGlobalInfoConfig.sGlobalInfoAppDisp                 
    static let sGlobalInfoAppCopyRight:String                            = AppGlobalInfoConfig.sGlobalInfoAppCopyRight            
    static let sGlobalInfoAppLogFilespecMaxSize:Int64                    = AppGlobalInfoConfig.sGlobalInfoAppLogFilespecMaxSize
    static let bGlobalInfoAppAutoSendCrashLog:Bool                       = AppGlobalInfoConfig.bGlobalInfoAppAutoSendCrashLog       
    static let bGlobalInfoAppAutoSendCrashLogTesting:Bool                = AppGlobalInfoConfig.bGlobalInfoAppAutoSendCrashLogTesting
    static let sGlobalInfoAppLogFilespec:String                          = AppGlobalInfoConfig.sGlobalInfoAppLogFilespec          
    static let sGlobalInfoAppLastGoodLogFilespec:String                  = AppGlobalInfoConfig.sGlobalInfoAppLastGoodLogFilespec  
    static let sGlobalInfoAppLastCrashLogFilespec:String                 = AppGlobalInfoConfig.sGlobalInfoAppLastCrashLogFilespec 
    static let sGlobalInfoAppCrashMarkerFilespec:String                  = AppGlobalInfoConfig.sGlobalInfoAppCrashMarkerFilespec

    // <<CHICKEN-TRACKS>> 08/04/2026 - NOT mirroring 'sGlobalInfoAppExceptionRawFilespec'/
    // 'sGlobalInfoAppTrapRawFilespec' as statics here too (unlike the other constants above) -
    // this class already exposes them as INSTANCE properties below (for main.m's ObjC access),
    // and a static + instance member of the identical name on the same @objcMembers class appears
    // to break the property's Objective-C bridging (confirmed empirically - the class-method form
    // works fine alone, the instance-property form works fine alone, but NOT declared together
    // under the same name). Swift-side static access, if ever needed, should go straight to
    // 'AppGlobalInfoConfig.sGlobalInfoAppExceptionRawFilespec' instead...

    static let sGlobalInfoAppMemPressureWarningMarkerFilespec:String     = "AppMemPressureWarningMarker.txt"
                                                                           // Companion marker written when the GCD memory pressure
                                                                           // source fires a '.warning' event.  Presence at next launch
                                                                           // qualifies a crash-marker hit as a probable jetsam kill...
    static let sGlobalInfoAppMemPressureCriticalMarkerFilespec:String    = "AppMemPressureCriticalMarker.txt"
                                                                           // Companion marker written (upgrading the warning marker)
                                                                           // when the GCD memory pressure source fires a '.critical'
                                                                           // event.  Presence at next launch qualifies a crash-marker
                                                                           // hit as a near-certain jetsam kill (no-warning removal)...
                                                                                                                                         
    static let bUseApplicationShortTitle:Bool                            = AppGlobalInfoConfig.bUseApplicationShortTitle            
    static let sApplicationTitle:String                                  = AppGlobalInfoConfig.sApplicationTitle                  
    static let sApplicationShortTitle:String                             = AppGlobalInfoConfig.sApplicationShortTitle             
    static let sHelpBasicFileExt:String                                  = AppGlobalInfoConfig.sHelpBasicFileExt                  

    // ------------------------------------------------------------------------------------------------------
    // 
    // Control of the 'app' component options is by Xcode 'define(s)':
    //
    //     Xcode: -> Project -> Target -> 
    //                   Build Settings -> Swift Compiler - Custom Flags -> Other Swift Flags
    //                       Value: -Dxxx (where xxx is one of the defines below)
    //
    //                              USE_APP_LOGGING_BY_VISITOR
    //                              ENABLE_APP_USER_AUTHENTICATION
    //                              ENABLE_APP_USER_AUTH_TYPE
    //                              ENABLE_APP_PARSECORE_FOR_SWIFT
    //                              ENABLE_APP_GLOBALINFO_FOR_PARSECORE
    //                              ENABLE_APP_GLOBALINFO_FOR_PARSECORE_DATA
    //                              ENABLE_APP_IAP_CAPABILITY
    //                              ENABLE_APP_ALARM_CAPABILITY
    //                              ENABLE_APP_LEGACY_CORELOC2
    //                              ENABLE_APP_DELEGATE_EXTENSIONS
    //                              ENABLE_DRC_BUILD_DISTRIBUTION
    //                              INSTANTIATE_VV_AUTOMATION                      // (Debug builds on SDMM198/DRCMBP6 ONLY - never Release)
    //                              INSTANTIATE_APP_VV
    //                              INSTANTIATE_APP_VV_UIKIT_ALERTS
    //                              INSTANTIATE_APP_VMA
    //                              INSTANTIATE_APP_OBJCSWIFTBRIDGE
    //                              INSTANTIATE_APP_JMSWIFTDATAMANAGER
    //                              INSTANTIATE_APP_SWIFTDATAMANAGER
    //                              INSTANTIATE_APP_PFADMINSDATAMODEL
    //                              INSTANTIATE_APP_METRICKITMANAGER
    //                              INSTANTIATE_APP_USERNOTIFICATIONSMANAGER
    //                              INSTANTIATE_APP_PARSECOREMANAGER
    //                              INSTANTIATE_APP_PARSECOREBKGDDATAREPO
    //                              INSTANTIATE_APP_PARSECOREBKGDDATAREPO2
    //                              INSTANTIATE_APP_PARSECOREBKGDDATAREPO3
    //                              INSTANTIATE_APP_PARSECOREBKGDDATAREPO4
    //                              INSTANTIATE_APP_PARSECOREBKGDDATAREPO5
    //                              INSTANTIATE_APP_PARSECOREBKGDDATAREPO6
    //                              INSTANTIATE_APP_CORELOCATIONSUPPORT
    //                              INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT
    //                              INSTANTIATE_APP_NWSWEATHERMODELOBSERVABLE
    //                              INSTANTIATE_APP_MENUBARSTATUSBAR
    //                              INSTANTIATE_APP_WINDOWPOSITIONMANAGER
    //                              INSTANTIATE_APP_BIGTESTTRACKING
    //                              INSTANTIATE_APP_GOOGLEADMOBMOBILEADS
    //                              INSTANTIATE_APP_GLOBALMEMORYOVERLAY
    //                              INSTANTIATE_APP_IPHONEDUOHINGE
    //
    // ------------------------------------------------------------------------------------------------------

    // Various 'app' component options:

    static let bIsAppLoggingByVisitor:Bool                               =
    {
    #if USE_APP_LOGGING_BY_VISITOR
        return true
    #else
        return false
    #endif
    }()

    static let sAppLoggingMethod:String                                  =
    {
    #if USE_APP_LOGGING_BY_VISITOR
        return "Visitor-based Logging (with XCGLogger)"
    #else
        return "Simple-Logging (Console 'print' with timestamps)"
    #endif
    }()

    static let isUserAuthenticationAvailable:Bool                        =
    {
    #if ENABLE_APP_USER_AUTHENTICATION
        return true
    #else
        return false
    #endif
    }()

    static let isUserAuthTypeAvailable:Bool                              =
    {
    #if ENABLE_APP_USER_AUTH_TYPE
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledParseCoreForSwift:Bool                           =
    {
    #if ENABLE_APP_PARSECORE_FOR_SWIFT
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledGlobalInfoForParseCore:Bool                      =
    {
    #if ENABLE_APP_GLOBALINFO_FOR_PARSECORE
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledGlobalInfoForParseCoreData:Bool                  =
    {
    #if ENABLE_APP_GLOBALINFO_FOR_PARSECORE_DATA
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledAppIAPCapability:Bool                            =
    {
    #if ENABLE_APP_IAP_CAPABILITY
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledAppAlarmCapability:Bool                          =
    {
    #if ENABLE_APP_ALARM_CAPABILITY
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledAppLegacyCoreLoc2:Bool                           =
    {
    #if ENABLE_APP_LEGACY_CORELOC2
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledAppDelegateExtensions:Bool                       =
    {
    #if ENABLE_APP_DELEGATE_EXTENSIONS
        return true
    #else
        return false
    #endif
    }()

    static let isEnabledAppDrcBuildDistribution:Bool                     =
    {
    #if ENABLE_DRC_BUILD_DISTRIBUTION
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppVV:Bool                                    =
    {
    #if INSTANTIATE_APP_VV
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppVVUIKitAlerts:Bool                         =
    {
    #if INSTANTIATE_APP_VV_UIKIT_ALERTS
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppVMA:Bool                                   =
    {
    #if INSTANTIATE_APP_VMA
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppObjCSwiftBridge:Bool                       =
    {
    #if INSTANTIATE_APP_OBJCSWIFTBRIDGE
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppJmSwiftDataManager:Bool                    =
    {
    #if INSTANTIATE_APP_JMSWIFTDATAMANAGER
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppSwiftDataManager:Bool                      =
    {
    #if INSTANTIATE_APP_SWIFTDATAMANAGER
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppPFAdminsDataModel:Bool                     =
    {
    #if INSTANTIATE_APP_PFADMINSDATAMODEL
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppMetricKitManager:Bool                      =
    {
    #if INSTANTIATE_APP_METRICKITMANAGER
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppUserNotificationsManager:Bool              =
    {
    #if INSTANTIATE_APP_USERNOTIFICATIONSMANAGER
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppParseCoreManager:Bool                      =
    {
    #if INSTANTIATE_APP_PARSECOREMANAGER
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppParseCoreBkgdDataRepo:Bool                 =
    {
    #if INSTANTIATE_APP_PARSECOREBKGDDATAREPO
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppParseCoreBkgdDataRepo2:Bool                =
    {
    #if INSTANTIATE_APP_PARSECOREBKGDDATAREPO2
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppParseCoreBkgdDataRepo3:Bool                =
    {
    #if INSTANTIATE_APP_PARSECOREBKGDDATAREPO3
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppParseCoreBkgdDataRepo4:Bool                =
    {
    #if INSTANTIATE_APP_PARSECOREBKGDDATAREPO4
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppParseCoreBkgdDataRepo5:Bool                =
    {
    #if INSTANTIATE_APP_PARSECOREBKGDDATAREPO5
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppParseCoreBkgdDataRepo6:Bool                =
    {
    #if INSTANTIATE_APP_PARSECOREBKGDDATAREPO6
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppCoreLocationSupport:Bool                   =
    {
    #if INSTANTIATE_APP_CORELOCATIONSUPPORT
        return true
    #else
        return false
    #endif
    }()

    // <<CHICKEN-TRACKS>> (11/10/2026) v1.8001 - 'Sashido CLLoc auto-sync is present' is now decided by the App's own flag (Sashido exists ONLY in VV and VMA),
    //                    not by INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT (that flag is no longer consulted for this decision)...

    static let bInstantiateAppCoreLocationAutoSyncSupport:Bool           =
    {
//  #if INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT
    #if INSTANTIATE_APP_VV || INSTANTIATE_APP_VMA
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppNWSWeatherModelObservable:Bool             =
    {
    #if INSTANTIATE_APP_NWSWEATHERMODELOBSERVABLE
        return true
    #else
        return false
    #endif
    }()
    
    static let bInstantiateAppMenuBarStatusBar:Bool                      =
    {
    #if INSTANTIATE_APP_MENUBARSTATUSBAR
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppWindowPositionManager:Bool                 =
    {
    #if INSTANTIATE_APP_WINDOWPOSITIONMANAGER
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppBigTestTracking:Bool                       =
    {
    #if INSTANTIATE_APP_BIGTESTTRACKING
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppGoogleAdMobMobileAds:Bool                  =
    {
    #if INSTANTIATE_APP_GOOGLEADMOBMOBILEADS
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppGlobalMemoryOverlay:Bool                   =
    {
    #if INSTANTIATE_APP_GLOBALMEMORYOVERLAY
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateVVScreenCaptureOverlay:Bool                   =
    {
    #if INSTANTIATE_VV_SCREENCAPTURE_OVERLAY
        return true
    #else
        return false
    #endif
    }()

    static let bInstantiateAppiPhoneDuoHinge:Bool                        =
    {
    #if INSTANTIATE_APP_IPHONEDUOHINGE
        return true
    #else
        return false
    #endif
    }()

    // <<CHICKEN-TRACKS>> 12/17/2026 - Jenkins 'AutomatedSaturdayReports' URL bridge (probe/reports routes + loopback callback).
    //                                 Set ONLY in the Debug 'OTHER_SWIFT_FLAGS' of the build installed on SDMM198/DRCMBP6 - never in Release
    //                                 (JMAAppArchiver builds Release for the Therapists, so the code is not even compiled into those builds).

    static let bInstantiateVVAutomation:Bool                             =
    {
    #if INSTANTIATE_VV_AUTOMATION
        return true
    #else
        return false
    #endif
    }()

    // Various 'app' component controls:

    static let eUseLatitudeLongitudePrecision:CLLocationPrecision        = AppGlobalInfoConfig.eUseLatitudeLongitudePrecision
    static let bAppIsADrcBuildDistribution:Bool                          = AppGlobalInfoConfig.bAppIsADrcBuildDistribution
    static let bAppShouldShowLogFiles:Bool                               = AppGlobalInfoConfig.bAppShouldShowLogFiles
    static let bEnableAppDevSwiftDataRecovery:Bool                       = AppGlobalInfoConfig.bEnableAppDevSwiftDataRecovery               
    static let bPerformAppObjCSwiftBridgeTest:Bool                       = AppGlobalInfoConfig.bPerformAppObjCSwiftBridgeTest               
    static let bAppMetricKitManagerSendDiagnostics:Bool                  = AppGlobalInfoConfig.bAppMetricKitManagerSendDiagnostics          
    static let bAppMetricKitManagerSendMetrics:Bool                      = AppGlobalInfoConfig.bAppMetricKitManagerSendMetrics              
    static let bIssueTestAppUserNotifications:Bool                       = AppGlobalInfoConfig.bIssueTestAppUserNotifications               
    static let bIssueShortAppUserNotifications:Bool                      = AppGlobalInfoConfig.bIssueShortAppUserNotifications              
    static let bPerformAppCoreLocationTesting:Bool                       = AppGlobalInfoConfig.bPerformAppCoreLocationTesting               
    static let bPerformAppDevTesting:Bool                                = AppGlobalInfoConfig.bPerformAppDevTesting                        
    static let bEnableAppReleaseDownloads:Bool                           = AppGlobalInfoConfig.bEnableAppReleaseDownloads                   
    static let bEnableAppAdsPlaceholder:Bool                             = AppGlobalInfoConfig.bEnableAppAdsPlaceholder                     
    static let bEnableAppAdsTesting:Bool                                 = AppGlobalInfoConfig.bEnableAppAdsTesting                         
    static let sAdSenseAppAdsTesting:String                              = AppGlobalInfoConfig.sAdSenseAppAdsTesting                      
    static let bEnableAppAdsProduction:Bool                              = AppGlobalInfoConfig.bEnableAppAdsProduction                      
    static let sAdSenseAppAdsProduction:String                           = AppGlobalInfoConfig.sAdSenseAppAdsProduction                   
    static let bEnableAppRevenueCatTesting:Bool                          = AppGlobalInfoConfig.bEnableAppRevenueCatTesting                  
    static let bEnableAppRevenueCatProduction:Bool                       = AppGlobalInfoConfig.bEnableAppRevenueCatProduction               
    static let bTestStringManipulations:Bool                             = AppGlobalInfoConfig.bTestStringManipulations                     
    static let bTestAppBigTestTracking1:Bool                             = AppGlobalInfoConfig.bTestAppBigTestTracking1                     
    static let bTestAppBigTestTracking2:Bool                             = AppGlobalInfoConfig.bTestAppBigTestTracking2                     
    static let bTestAppDeepCopyUtility:Bool                              = AppGlobalInfoConfig.bTestAppDeepCopyUtility                      
    static let sAppUploadNotifyFrom:String                               = AppGlobalInfoConfig.sAppUploadNotifyFrom                       
    static let iAlertViaSwiftUITimeout:Double                            = AppGlobalInfoConfig.iAlertViaSwiftUITimeout                    
    static let iAlertViaUIKitTimeout:Double                              = AppGlobalInfoConfig.iAlertViaUIKitTimeout                      

    // ----------------------------------------------------------
    // Extra Apple App 'group' settings
    // ----------------------------------------------------------

    static let sAppGroupId:String                                        = AppGlobalInfoConfig.sAppGroupId
//  static let sAppGroupId:String                                        = "group.net.justmacapps.sharedDivorcePack"

    // ----------------------------------------------------------
    // Extra DivorcePack config
    // ----------------------------------------------------------

    static let sAppName:String                                           = AppGlobalInfo.sGlobalInfoAppId
    static let sAppBundleId:String                                       = "net.justmacapps.divorcepack"
    static let sAppVersion:String                                        = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    static let sAppBuild:String                                          = Bundle.main.infoDictionary?["CFBundleVersion"]            as? String ?? "1"

    // <<CHICKEN-TRACKS>> Swift 6 migration (Section 12, NWSNexRadRadarApp2) — flagged SENDABLE.
    // Changed 'var' -> 'let': confirmed via grep this is never reassigned anywhere in the codebase.

    static let sAppVersionBuild:String                                   = "\(sAppVersion) (\(sAppBuild))"

    // ----------------------------------------------------------
    // Feature flags (forwarded from AppGlobalInfoConfig)
    // ----------------------------------------------------------

//  static let bEnableAppAdsProduction                                   = AppGlobalInfoConfig.bEnableAppAdsProduction
    static let bEnableAppAdsDevelopment                                  = AppGlobalInfoConfig.bEnableAppAdsDevelopment
    static let bEnableProTier                                            = AppGlobalInfoConfig.bEnableProTier
    static let bEnableFamilyTier                                         = AppGlobalInfoConfig.bEnableFamilyTier
    static let bUseFirebaseAuth                                          = AppGlobalInfoConfig.bUseFirebaseAuth
    static let sVaporBaseURL                                             = AppGlobalInfoConfig.sVaporBaseURL
    static let bLoadSampleDataOnFirstLaunch                              = AppGlobalInfoConfig.bLoadSampleDataOnFirstLaunch

    // ----------------------------------------------------------
    // Environment
    // ----------------------------------------------------------

    static var bIsSimulator:Bool
    {
    #if targetEnvironment(simulator)
        return true
    #else
        return false
    #endif
    }

    static var bIsDebugBuild:Bool
    {
    #if DEBUG
        return true
    #else
        return false
    #endif
    }

    // Various 'App' (tracking) information:

           var bGlobalInfoInitHasRun:Bool                                = false
           var bGlobalInfoPostInitHasRun:Bool                            = false
           var tiGlobalAppStartTime:TimeInterval                         = ProcessInfo.processInfo.systemUptime

           var dblGlobalAppUptime:Double
           {
               let dblCurrentUptime:Double = ProcessInfo.processInfo.systemUptime
               
               return(dblCurrentUptime - tiGlobalAppStartTime)
           }

           var sGlobalAppUptime:String
           {
               let cAppUptimeDays:Int         = (Int(dblGlobalAppUptime) / 86400)
               let cAppUptimeHours:Int        = (Int(dblGlobalAppUptime) / 3600 % 24)
               let cAppUptimeMinutes:Int      = (Int(dblGlobalAppUptime) / 60   % 60)
               let cAppUptimeSeconds:Int      = (Int(dblGlobalAppUptime) % 60)

               return String(format:"%02d:%02d:%02d:%02d", cAppUptimeDays, cAppUptimeHours, cAppUptimeMinutes, cAppUptimeSeconds)
           }

           var sGlobalSystemUptime:String
           {
               // <<CHICKEN-TRACKS>> Was reading the stored 'tiGlobalAppStartTime' (system uptime captured at app launch - frozen).
               //                    Now reads the LIVE system uptime on every access, so this reports the current 'System Uptime'.
           //  let dblCurrentAppUptime:Double = self.tiGlobalAppStartTime
               let dblCurrentAppUptime:Double = ProcessInfo.processInfo.systemUptime
               let cAppUptimeDays:Int         = (Int(dblCurrentAppUptime) / 86400)
               let cAppUptimeHours:Int        = (Int(dblCurrentAppUptime) / 3600 % 24)
               let cAppUptimeMinutes:Int      = (Int(dblCurrentAppUptime) / 60   % 60)
               let cAppUptimeSeconds:Int      = (Int(dblCurrentAppUptime) % 60)

               return String(format:"%02d:%02d:%02d:%02d", cAppUptimeDays, cAppUptimeHours, cAppUptimeMinutes, cAppUptimeSeconds)
           }

    // Various 'ProcessInfo' information:

           var sGlobalProcessInfoSystemUptime:TimeInterval               = 0.0000
           var sGlobalProcessInfoOSVersion:OperatingSystemVersion        = OperatingSystemVersion()
           var sGlobalProcessInfoHostName:String                         = "-unknown-"
           var sGlobalProcessInfoSystemName:String                       = "-unknown-"
           var sGlobalProcessInfoSystemVersion:String                    = "-unknown-"
           var sGlobalProcessInfoProcessorCount:Int                      = 0
           var sGlobalProcessInfoProcessorCountActive:Int                = 0
           var sGlobalProcessInfoPhysicalMemory:UInt64                   = 0
           var sGlobalProcessInfoProcessIdentifier:Int32                 = 0
           var sGlobalProcessInfoProcessName:String                      = "-unknown-"
           var bGlobalProcessInfoIsiOSAppOnMac:Bool                      = false

        #if os(macOS)
           var sGlobalProcessInfoMacOSUserName:String                    = "-unknown-"
           var sGlobalProcessInfoMacOSFullUserName:String                = "-unknown-"
        #endif

    // Various 'device' information:

           var sGlobalDeviceMachineIdentifier:String                     = "-unknown-"  // e.g. "iPad14,6" or "Mac15,3"
           var sGlobalDeviceCPUType:String                               = "-unknown-"  // e.g. "Apple M4"
           var sGlobalDeviceCPUArchitecture:String                       = "-unknown-"  // e.g. "ARM64"
           var sGlobalDeviceCPUSubtype:String                            = "-unknown-"  // e.g. "ARM64E"
           var iGlobalDeviceCPUPhysicalCores:Int                         = 0
           var iGlobalDeviceCPULogicalCores:Int                          = 0

  @nonobjc var iGlobalDeviceType:AppGlobalDeviceType                     = AppGlobalDeviceType.appGlobalDeviceUndefined
           var sGlobalDeviceType:String                                  = "-unknown-"   // Values: "Mac", "iPad", "iPhone, "AppleWatch"
           var bGlobalDeviceIsMac:Bool                                   = false
           var bGlobalDeviceIsIPad:Bool                                  = false
           var bGlobalDeviceIsIPhone:Bool                                = false
           var bGlobalDeviceIsAppleWatch:Bool                            = false
           var bGlobalDeviceIsXcodeSimulator:Bool                        = false

           // <<CHICKEN-TRACKS>> On-device AI (Apple Intelligence / FoundationModels) detection —
           // added 09/09/2026, agreed architecture: THREE flags, not two (revised same day after
           // Daryl caught the gap — OS-support alone doesn't capture 'OS is new enough but THIS
           // device's silicon isn't eligible', e.g. iPhone 14 Pro Max on iOS 27 Beta 8: OS flag is
           // true, hardware flag is false; A17 Pro/M-series is Apple Intelligence's real floor, not
           // just the OS version). 'OS supports' and 'hardware supports' are both launch-time
           // constants (computed once below in init(), like every other bGlobalDevice* flag) —
           // neither the OS version nor a device's physical chip can change mid-session. 'Has
           // on-device AI' is deliberately NOT cached the same way: Apple Intelligence can be toggled
           // on/off in Settings, or the on-device model can finish downloading, while VMA keeps
           // running through a workday — so it's a computed property, re-read live via
           // SystemLanguageModel.default.availability on every access, matching the explicit
           // reasoning already used for this exact check in
           // JMAAppIntentsSample1/AppIntentSample1ModelObservable.swift. No per-app ENABLE_* gate is
           // used (see the canImport(FoundationModels) note above the import) — @available guards
           // below keep this safe to compile at any deployment target across the app fleet (VV's
           // iOS 17.0 base included). bGlobalDeviceHWSupportsOnDeviceAI is derived from the
           // same SystemLanguageModel.default.availability call, cached once in init(): only
           // .unavailable(.deviceNotEligible) maps to hardware-ineligible — .appleIntelligenceNotEnabled
           // and .modelNotReady both mean the hardware itself is fine, just not currently toggled
           // on/ready, which is exactly the distinction bGlobalDeviceHasOnDeviceAI still needs to
           // capture live (unchanged below).

           var bGlobalDeviceOSSupportsOnDeviceAI:Bool                    = false
           var bGlobalDeviceHWSupportsOnDeviceAI:Bool                    = false
           var bGlobalDeviceHasOnDeviceAI:Bool
           {
           #if canImport(FoundationModels)
               guard self.bGlobalDeviceOSSupportsOnDeviceAI 
               else { return false }

               if #available(iOS 26.0, macOS 26.0, *)
               {
                   switch SystemLanguageModel.default.availability
                   {
                   case .available:
                       return true
                   case .unavailable:
                       return false
                   }
               }
               else
               {
                   return false
               }
           #else
               return false
           #endif
           }

           var cgfGlobalDeviceImageSizeForQR:CGFloat                     = 64

           var sGlobalDeviceName:String                                  = "-unknown-"
           var sGlobalDeviceSystemName:String                            = "-unknown-"
           var sGlobalDeviceSystemVersion:String                         = "-unknown-"
           var sGlobalDeviceModel:String                                 = "-unknown-"
           var sGlobalDeviceLocalizedModel:String                        = "-unknown-"

  @nonobjc var uuidGlobalDeviceIdForVendor:UUID?                         = nil

           // <<CHICKEN-TRACKS>> (11/10/2026) 'sGlobalDeviceUniqueId' - ONE identity string valid on every platform, identical in every App on the device:
           //                    iOS   = 'identifierForVendor' (same across all JustMacApps apps under the one team ID)
           //                    macOS = the hardware UUID ('IOPlatformUUID') - hardware-bound, so it does NOT follow a Time Machine clone
           //                    (unlike the per-App 'uuidGlobalDeviceIdForVendor' Mac value above, which is generated + stored in UserDefaults for SSE echo suppression).
           //                    Any other platform keeps "-unknown-".
           var sGlobalDeviceUniqueId:String                              = "-unknown-"

       #if os(iOS)
  @nonobjc var idiomGlobalDeviceUserInterfaceIdiom:UIUserInterfaceIdiom? = nil
           var iGlobalDeviceUserInterfaceIdiom:Int                       = 0
           var fGlobalDeviceCurrentBatteryLevel:Float                    = 1.0
       #endif

           var fGlobalDeviceScreenSizeWidth:Float                        = 0.0
           var fGlobalDeviceScreenSizeHeight:Float                       = 0.0
           var iGlobalDeviceScreenSizeScale:Int                          = 0

       #if os(iOS)
           var sGlobalDeviceOrientation:String                           = "unknown"
                                                                           // Values: "unknown", "portrait", "portraitUpsideDown",
                                                                           //         "landscapeLeft", "landscapeRight",
                                                                           //         "faceUp", and "faceDown"...
           var bGlobalDeviceOrientationIsPortrait:Bool                   = false
           var bGlobalDeviceOrientationIsLandscape:Bool                  = false
           var bGlobalDeviceOrientationIsFlat:Bool                       = false
           var bGlobalDeviceOrientationIsInvalid:Bool                    = false
       #endif

   // Various 'auth' (authentication) information:

 @nonobjc var iGlobalAuthType:AppGlobalAuthType                          = AppGlobalAuthType.appGlobalAuthTypeUndefined
          var sGlobalAuthType:String                                     = "-unknown-"   // Values: "Undefined", "User", "Patient",
          var bGlobalAuthTypeIsUndefined:Bool                            = false
          var bGlobalAuthTypeIsUser:Bool                                 = false
          var bGlobalAuthTypeIsPatient:Bool                              = false
          var bGlobalAuthTypeIsTherapist:Bool                            = false
          var bGlobalAuthTypeIsOffice:Bool                               = false
          var bGlobalAuthTypeIsDev:Bool                                  = false

    // Various 'app' information:

           var sAppCategory:String                                       = "-unknown-"
           var sAppDisplayName:String                                    = "-unknown-"
           var sAppBundleIdentifier:String                               = "-unknown-"
           var sAppVersionAndBuildNumber:String                          = "-unknown-"
           // <<CHICKEN-TRACKS>> 10/01/2026 - the running binary's Mach-O LC_UUID (same value 'dwarfdump --uuid' reports
           // for the matching dSYM) - the reliable key from a crash log back to its archive/dSYM. See 'getAppBuildUUID()'.
           var sAppBuildUUID:String                                      = "-unknown-"
           var sAppCopyright:String                                      = "-unknown-"
           var sAppUserDefaultsFileLocation:String                       = "-unknown-"

    // <<CHICKEN-TRACKS>> Added 08/04/2026 - instance-property mirrors of the static
    // 'sGlobalInfoAppExceptionRawFilespec'/'sGlobalInfoAppTrapRawFilespec' constants above, for
    // main.m to consume. Every EXISTING AppGlobalInfo access from main.m goes through the
    // singleton instance ('AppGlobalInfo *appInfo = [AppGlobalInfo shared]; appInfo.xxx') - bare
    // static/class-level members (accessed as '[AppGlobalInfo xxx]') are not reliably bridged to
    // Objective-C in this build, confirmed the hard way. Keep both forms: the static 'let' above
    // remains the single source of truth for Swift-side (Phase 2) consumption; these instance
    // wrappers exist ONLY so main.m has a proven-working access path...

           var sGlobalInfoAppExceptionRawFilespec:String                 { AppGlobalInfoConfig.sGlobalInfoAppExceptionRawFilespec }
           var sGlobalInfoAppTrapRawFilespec:String                      { AppGlobalInfoConfig.sGlobalInfoAppTrapRawFilespec }

           var bAppIsInTheBackground:Bool                                = false
                                                                           // false: App is NOT in the Background...
                                                                           // true:  App is NOW in the Background...

           // <<CHICKEN-TRACKS>> (2026-09-29, iPhone Duo prep; re-applied 2026-10-02) — unlike
           // 'bAppIsInTheBackground' above (set by THIS class's own NotificationCenter observers - a genuine
           // OS/process-level event AppGlobalInfo can subscribe to on its own), iOS has NO screen- or
           // device-level API for fold/hinge state - it is delivered ONLY to a live View (SwiftUI's
           // '.onHingeChange', or UIKit's 'UIHingeInteraction'/'UIView.reservedRegions()'). So for this one
           // piece of state the flow is necessarily inverted: View -> 'AppFoldStateObservable' -> here, via
           // 'setFoldHingeState()' below, rather than an OS hook owned by this class. See that Observable's
           // own header CHICKEN-TRACKS for why it writes here BEFORE touching any of its own '@Published'
           // properties - the ~18+ non-View consumers of this singleton (per the CHICKEN-TRACKS on
           // 'appGlobalInfo' itself) have no Combine subscription to be notified through, so they must never
           // read a value here that's stale relative to what the same hinge event is about to deliver to Views.

           var eGlobalFoldHingeStatus:AppGlobalFoldHingeStatus          = .appGlobalFoldHingeStatusUndefined
           var dblGlobalFoldHingeAngleDegrees:Double                    = 0.0000
           var bGlobalDeviceIsFoldable:Bool                             = false
                                                                           // Stays 'false' for the life of the
                                                                           // process on non-foldable hardware.
                                                                           // Latched 'true' the FIRST time ANY
                                                                           // real (non-'undefined') hinge event
                                                                           // arrives - inferred from actual
                                                                           // behavior, never asserted from
                                                                           // device identity/model string (Apple's
                                                                           // own iPhone Duo guidance explicitly
                                                                           // discourages device-type detection).

    #if os(iOS)
           var dispatchSourceMemoryPressure:DispatchSourceMemoryPressure? = nil
                                                                           // GCD memory pressure source retained here to prevent
                                                                           // ARC release.  Set up in runPostInitializationTasks().
                                                                           // Fires '.warning' before jetsam is possible and
                                                                           // '.critical' when jetsam is imminent...
    #endif

#if USE_APP_LOGGING_BY_VISITOR
    // App 'delegate' Visitor:

           var jmAppDelegateVisitor:JmAppDelegateVisitor?                = nil
                                                                           // 'jmAppDelegateVisitor' MUST remain declared this way
                                                                           // as having it reference the 'shared' instance of 
                                                                           // JmAppDelegateVisitor causes a circular reference
                                                                           // between the 'init()' methods of the 2 classes...

//  // App <global> Message(s) 'stack' cached before XCGLogger is available:
//
//         var listPreXCGLoggerMessages:[String]                         = [String]()
#endif

    // <<CHICKEN-TRACKS>> Centralized ParseCore (Client) initialization state added.
    // All 'JmAppParseCoreBkgdDataRepo*' instances now funnel through 'ensureParseCoreIsInitialized()'
    // below instead of each independently calling 'Parse.initialize(with:)' - avoids relying on
    // 'performBlockCatchingException' to silently no-op on 2nd/3rd/4th redundant init attempts,
    // which was proving unreliable on some Intel simulator hosts (04/2026 - Repo/Repo2/Repo3/Repo4
    // each had a different half-fix for this; consolidated here 'once and for all')...

#if ENABLE_APP_GLOBALINFO_FOR_PARSECORE
            var parseConfig:ParseClientConfiguration?                    = nil

    private let parseCoreInitCondition:NSCondition                       = NSCondition()
    private var bIsParseCoreInitialized:Bool                             = false
    private var bHasParseCoreInitBeenCalled:Bool                         = false

    // <<CHICKEN-TRACKS>> (2026-09-15) — optional runtime override hook. An App that has its own
    // Parse-settings UI/manager (e.g. WorkRoute's ParseServerSettingsManager) registers this
    // closure at launch (see WorkRouteApp.swift's 'registerParseCoreCredentialsProvider()' - it
    // MUST run before 'jmAppDelegateVisitor' is first touched, see that file's own CHICKEN-TRACKS)
    // to supply real/user-edited server credentials instead of the hardcoded defaults above.
    // Deliberately typed as a plain tuple, never a reference to any Parse-settings-specific model
    // type (e.g. NOT 'ParseServerSettings') - this file is synced byte-for-byte into every App
    // (PACK Apps included), and a type it doesn't have would break every App that lacks it. Nil
    // (the default) means "no override registered - use the hardcoded AppGlobalInfoConfig values",
    // which is the correct, silent, expected behavior for any App with no Parse-settings UI at all.
    //
    // <<CHICKEN-TRACKS>> Marked '@MainActor' because the realistic registrant (a per-App
    // ObservableObject settings manager, e.g. WorkRoute's ParseServerSettingsManager) is itself
    // @MainActor - same reasoning as every other @MainActor closure already threaded through this
    // 'nonisolated(unsafe)' class. Called via 'runOnMainActorSync()' below (see that method's own
    // CHICKEN-TRACKS), not directly - 'initializeParseCore()' is itself nonisolated.

    public var parseCoreCredentialsProvider:(@MainActor () -> (sScheme:String, sHost:String, sPath:String, sApplicationId:String, sRestApiKey:String, sClientKey:String, sMasterKey:String)?)? = nil
#endif

#if ENABLE_APP_GLOBALINFO_FOR_PARSECORE_DATA
    // <<CHICKEN-TRACKS>> (2026-09-15) — mirrors of AppGlobalInfoConfig's Parse default credentials
    // (same pattern as every other AppGlobalInfoConfig-forwarded constant in this file) - this is
    // how the literal hardcoded values get INTO this file without ever being physically typed here,
    // keeping this shared/synced file's own text identical to what it always was for any App that
    // doesn't define ENABLE_APP_GLOBALINFO_FOR_PARSECORE at all (the PACK Apps).

    static  let sParseCoreDefaultScheme:String                           = AppGlobalInfoConfig.sParseCoreDefaultScheme
    static  let sParseCoreDefaultHost:String                             = AppGlobalInfoConfig.sParseCoreDefaultHost
    static  let sParseCoreDefaultPath:String                             = AppGlobalInfoConfig.sParseCoreDefaultPath
    static  let sParseCoreDefaultApplicationId:String                    = AppGlobalInfoConfig.sParseCoreDefaultApplicationId
    static  let sParseCoreDefaultRestApiKey:String                       = AppGlobalInfoConfig.sParseCoreDefaultRestApiKey
    static  let sParseCoreDefaultClientKey:String                        = AppGlobalInfoConfig.sParseCoreDefaultClientKey
    static  let sParseCoreDefaultMasterKey:String                        = AppGlobalInfoConfig.sParseCoreDefaultMasterKey
    static  let bAppExpectsParseCoreCredentialsProvider:Bool             = AppGlobalInfoConfig.bAppExpectsParseCoreCredentialsProvider
#endif

    // <<CHICKEN-TRACKS>> Swift 6 — added 2026-07-16 for VisitVerify (VV), revised same day after a
    // deadlock was found on-device. MainActor.assumeIsolated checks Swift Concurrency's internal
    // main-actor-executor association, NOT merely "is this the physical main thread". Apps that
    // launch via a Swift `@main` App struct always have that association established before any of
    // this code runs, so assumeIsolated is reliable there. VV launches via Objective-C (main.m ->
    // AppDelegate.m) and only reactively drops into Swift the first time AppDelegate touches
    // VVObjCSwiftEnvBridge — early enough in that ObjC-driven sequence that Swift's main-actor-
    // executor association can still be unset even though the code is genuinely running on the
    // physical main thread, causing assumeIsolated to trap with EXC_BREAKPOINT.
    //
    // First attempt (REVERTED — see below) checked Thread.isMainThread and fell back to
    // DispatchQueue.main.sync when false. That deadlocked: this method is called from inside
    // AppGlobalInfo.init(), which itself runs under the lazy `static let appGlobalInfo`'s
    // once-only initialization lock. When init() ran on a background thread (not main), the
    // DispatchQueue.main.sync fallback blocked that thread waiting for the main thread — but the
    // main thread's own later touch of AppGlobalInfo.appGlobalInfo/.shared blocked right back,
    // waiting on the very same lazy-init lock the background thread was already holding. Circular
    // wait, 0% CPU, permanent hang at the splash screen.
    //
    // Fix: never block/wait here at all — just execute directly, unconditionally, on whatever
    // thread called it. unsafeBitCast between a @MainActor closure and a plain closure is safe
    // (purely a compile-time annotation, identical ABI) — it satisfies the Swift 6 compiler without
    // adding any new runtime behavior. This is not a downgrade: before this file's Swift 6
    // migration, these UIDevice/UIScreen/UIApplication reads ran completely unguarded — no thread
    // check, no dispatch — and that is exactly what has been running safely in production across
    // all 20+ apps using this file for years. Swift 6 added a compile-time proof obligation for
    // these calls, not a new runtime hazard; unsafeBitCast satisfies the former while restoring the
    // latter to its long-proven original behavior. Since Thread.isMainThread is already true at
    // every existing call site in the 20+ @main apps (that's why assumeIsolated worked there), this
    // is a strict behavioral no-op for them too.

    private func runOnMainActorSync<T>(_ body: @escaping @MainActor () -> T) -> T
    {
        typealias NonIsolated = () -> T
        return unsafeBitCast(body, to: NonIsolated.self)()
    }

    // Private 'init()' to make this class a 'singleton':

    private override init()
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        super.init()

        self.bGlobalInfoInitHasRun = true

    #if USE_APP_LOGGING_BY_VISITOR
        appLogMsgViaGlobalCache("\(sCurrMethodDisp) Invoked...")
    #else
        appLogMsg("\(sCurrMethodDisp) Invoked...")
    #endif
        
        self.sGlobalProcessInfoSystemUptime         = ProcessInfo.processInfo.systemUptime
        self.sGlobalProcessInfoOSVersion            = ProcessInfo.processInfo.operatingSystemVersion
        self.sGlobalProcessInfoHostName             = ProcessInfo.processInfo.hostName
    //  self.sGlobalProcessInfoSystemName           = "MacOS v\(osVersion.majorVersion).\(osVersion.minorVersion).\(osVersion.patchVersion)"
        self.sGlobalProcessInfoSystemVersion        = ProcessInfo.processInfo.operatingSystemVersionString
        self.sGlobalProcessInfoProcessorCount       = ProcessInfo.processInfo.processorCount
        self.sGlobalProcessInfoProcessorCountActive = ProcessInfo.processInfo.activeProcessorCount
        self.sGlobalProcessInfoPhysicalMemory       = ProcessInfo.processInfo.physicalMemory
        self.sGlobalProcessInfoProcessIdentifier    = ProcessInfo.processInfo.processIdentifier
        self.sGlobalProcessInfoProcessName          = ProcessInfo.processInfo.processName         
        self.bGlobalProcessInfoIsiOSAppOnMac        = ProcessInfo.processInfo.isiOSAppOnMac

    #if os(macOS)
        self.sGlobalProcessInfoSystemName           = "MacOS v\(self.sGlobalProcessInfoOSVersion.majorVersion).\(self.sGlobalProcessInfoOSVersion.minorVersion).\(self.sGlobalProcessInfoOSVersion.patchVersion)"
        self.sGlobalProcessInfoMacOSUserName        = ProcessInfo.processInfo.userName
        self.sGlobalProcessInfoMacOSFullUserName    = ProcessInfo.processInfo.fullUserName

        self.iGlobalDeviceType                      = AppGlobalDeviceType.appGlobalDeviceMac
        self.sGlobalDeviceType                      = "Mac"   // Values: "Mac", "iPad", "iPhone, "AppleWatch"
        self.bGlobalDeviceIsMac                     = true
        self.bGlobalDeviceIsIPad                    = false
        self.bGlobalDeviceIsIPhone                  = false
        self.bGlobalDeviceIsAppleWatch              = false
        self.bGlobalDeviceIsXcodeSimulator          = false
        self.cgfGlobalDeviceImageSizeForQR          = 64

        let osVersion:OperatingSystemVersion        = ProcessInfo.processInfo.operatingSystemVersion 

        self.sGlobalDeviceName                      = ProcessInfo.processInfo.hostName
        self.sGlobalDeviceSystemName                = "MacOS v\(osVersion.majorVersion).\(osVersion.minorVersion).\(osVersion.patchVersion)"
        self.sGlobalDeviceSystemVersion             = ProcessInfo.processInfo.operatingSystemVersionString
        self.sGlobalDeviceModel                     = "-unknown-"
        self.sGlobalDeviceLocalizedModel            = "-unknown-"

        let ioServiceExpertDevice                   = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPlatformExpertDevice"))
        var sModelIdentifier:String?                = nil

        if let ioModelData:Data = IORegistryEntryCreateCFProperty(ioServiceExpertDevice, ("model" as CFString), kCFAllocatorDefault, 0).takeRetainedValue() as? Data
        {
            if let ioModelIdentifierCString = String(data:ioModelData, encoding:.utf8)?.cString(using:.utf8) 
            {
                sModelIdentifier = String(cString:ioModelIdentifierCString)
            }
        }

        IOObjectRelease(ioServiceExpertDevice)

        self.sGlobalDeviceModel                     = sModelIdentifier ?? "-unknown-"
        self.sGlobalDeviceLocalizedModel            = sModelIdentifier ?? "-unknown-"

        if let screenSize = NSScreen.main?.frame as CGRect?
        {
            self.fGlobalDeviceScreenSizeWidth       = Float(screenSize.width)
            self.fGlobalDeviceScreenSizeHeight      = Float(screenSize.height)
            self.iGlobalDeviceScreenSizeScale       = 1
        }

        // Get detailed CPU/chip information (macOS):
        
        self.sGlobalDeviceMachineIdentifier         = self.getDeviceMachineIdentifier()
        self.sGlobalDeviceCPUArchitecture           = self.getCPUArchitecture()
        self.sGlobalDeviceCPUSubtype                = self.getCPUSubtype()
        self.sGlobalDeviceCPUType                   = self.mapMachineIdentifierToCPUType(sMachineId:self.sGlobalDeviceMachineIdentifier)
        
        let cpuCoresMac                             = self.getCPUCoreCount()
        self.iGlobalDeviceCPUPhysicalCores          = cpuCoresMac.physical
        self.iGlobalDeviceCPULogicalCores           = cpuCoresMac.logical

        // Mac device UUID — generated once, persisted via JmUserDefaults.
        // Provides the same stable per-install identity as
        // UIDevice.current.identifierForVendor on iOS.
        // Used by SSEClient/CLLocsMessageConsumer for SSE echo suppression.

        let jmUserDefaultsMac:JmUserDefaults        = JmUserDefaults()
        let sSSEDeviceUUIDKey:String                = "sSSEDeviceUUID"

        if let sExistingUUID:String = jmUserDefaultsMac.getObjectForKey(sSSEDeviceUUIDKey) as? String,
           let existingUUID:UUID    = UUID(uuidString:sExistingUUID)
        {
            self.uuidGlobalDeviceIdForVendor = existingUUID

            appLogMsg("\(sCurrMethodDisp) <SSEBroker> Mac device UUID (existing) = [\(existingUUID.uuidString)]...")
        }
        else
        {
            let newUUID:UUID                 = UUID()
            jmUserDefaultsMac.setObjectForKey(newUUID.uuidString, forKey:sSSEDeviceUUIDKey)
            self.uuidGlobalDeviceIdForVendor = newUUID

            appLogMsg("\(sCurrMethodDisp) <SSEBroker> Mac device UUID (generated) = [\(newUUID.uuidString)]...")
        }

        // <<CHICKEN-TRACKS>> (11/10/2026) Unique device id for macOS = the hardware UUID (see 'sGlobalDeviceUniqueId')...

        self.sGlobalDeviceUniqueId                  = self.getMacHardwareUUID()
    #elseif os(iOS)
        // Get various 'device' setting(s):
        // (Alternate test: if UIDevice.current.userInterfaceIdiom == .pad { ... } ).

        self.iGlobalDeviceType                      = AppGlobalDeviceType.appGlobalDeviceUndefined
        self.sGlobalDeviceType                      = "-unknown-"

        // <<CHICKEN-TRACKS>> Swift 6 migration (Section 12, NWSNexRadRadarApp2) — UIDevice.current /
        // UIScreen.main are @MainActor-isolated APIs; this init() runs nonisolated by default. Wrapped
        // in MainActor.assumeIsolated rather than isolating the whole class, since AppGlobalInfo's
        // singleton is constructed once during app launch on the main thread (matches the existing
        // assumeIsolated idiom already used in JmAppSyncUpdatesOnMainThread.swift).
        // <<CHICKEN-TRACKS>> Swift 6 migration follow-up — flagged "sending 'self' risks causing data
        // races" (self, captured into this @MainActor closure from init()'s nonisolated context, is
        // non-Sendable). Whole-class @MainActor isolation was considered and rejected — several other
        // classes (CLRequestGoodItem, JmAppDelegateVisitor, AppSwiftDataManager) hold AppGlobalInfo as
        // a stored property, so isolating AppGlobalInfo would cascade @MainActor onto those too,
        // including a SwiftData model (CLRequestGoodItem) — exactly the kind of cascade this session
        // has been avoiding. Rebinding self to a nonisolated(unsafe) local sidesteps the diagnostic
        // without isolating anything: safe because init() is single-threaded by construction.
        // <<CHICKEN-TRACKS>> Swift 6 follow-up (2026-07-16, VV) — MainActor.assumeIsolated replaced
        // with runOnMainActorSync(); see the CHICKEN-TRACKS note above runOnMainActorSync's
        // declaration for why. Body below is unchanged.
        nonisolated(unsafe) let unsafeSelf          = self
        unsafeSelf.runOnMainActorSync
        { @MainActor in
        if UIDevice.current.localizedModel == "Mac"
        {
            unsafeSelf.iGlobalDeviceType                  = AppGlobalDeviceType.appGlobalDeviceMac
            unsafeSelf.sGlobalDeviceType                  = "Mac"
            unsafeSelf.bGlobalDeviceIsMac                 = true
        }
        else if UIDevice.current.localizedModel == "iPad"
        {
            unsafeSelf.iGlobalDeviceType                  = AppGlobalDeviceType.appGlobalDeviceIPad
            unsafeSelf.sGlobalDeviceType                  = "iPad"
            unsafeSelf.bGlobalDeviceIsIPad                = true
        }
        else if UIDevice.current.localizedModel == "iPhone"
        {
            unsafeSelf.iGlobalDeviceType                  = AppGlobalDeviceType.appGlobalDeviceIPhone
            unsafeSelf.sGlobalDeviceType                  = "iPhone"
            unsafeSelf.bGlobalDeviceIsIPhone              = true
        }
        else if UIDevice.current.localizedModel == "AppleWatch"
        {
            unsafeSelf.iGlobalDeviceType                  = AppGlobalDeviceType.appGlobalDeviceAppleWatch
            unsafeSelf.sGlobalDeviceType                  = "AppleWatch"
            unsafeSelf.bGlobalDeviceIsAppleWatch          = true
        }

        if (unsafeSelf.iGlobalDeviceType == AppGlobalDeviceType.appGlobalDeviceIPhone)
        {
            unsafeSelf.cgfGlobalDeviceImageSizeForQR      = 128
        }
        else
        {
            unsafeSelf.cgfGlobalDeviceImageSizeForQR      = 196
        }

        unsafeSelf.sGlobalDeviceName                      = UIDevice.current.name
        unsafeSelf.sGlobalDeviceSystemName                = UIDevice.current.systemName
        unsafeSelf.sGlobalDeviceSystemVersion             = UIDevice.current.systemVersion
        unsafeSelf.sGlobalDeviceModel                     = UIDevice.current.model
        unsafeSelf.sGlobalDeviceLocalizedModel            = UIDevice.current.localizedModel

        unsafeSelf.idiomGlobalDeviceUserInterfaceIdiom    = UIDevice.current.userInterfaceIdiom
        unsafeSelf.iGlobalDeviceUserInterfaceIdiom        = ((unsafeSelf.idiomGlobalDeviceUserInterfaceIdiom?.rawValue ?? 0) as Int)
        unsafeSelf.uuidGlobalDeviceIdForVendor            = UIDevice.current.identifierForVendor
        unsafeSelf.sGlobalDeviceUniqueId                  = (UIDevice.current.identifierForVendor?.uuidString ?? "-unknown-")   // <<CHICKEN-TRACKS>> (11/10/2026) iOS unique device id.
        unsafeSelf.fGlobalDeviceCurrentBatteryLevel       = UIDevice.current.batteryLevel

        if let screenSize = UIScreen.main.bounds as CGRect?
        {
            unsafeSelf.fGlobalDeviceScreenSizeWidth       = Float(screenSize.width)
            unsafeSelf.fGlobalDeviceScreenSizeHeight      = Float(screenSize.height)
            unsafeSelf.iGlobalDeviceScreenSizeScale       = Int(UIScreen.main.scale)
        }
        }   // End of runOnMainActorSync { ... } (UIDevice/UIScreen reads).

        self.sGlobalProcessInfoSystemName           = "\(self.sGlobalDeviceType) v\(self.sGlobalProcessInfoOSVersion.majorVersion).\(self.sGlobalProcessInfoOSVersion.minorVersion).\(self.sGlobalProcessInfoOSVersion.patchVersion)"

        // Get detailed CPU/chip information (iOS):
        
        self.sGlobalDeviceMachineIdentifier         = self.getDeviceMachineIdentifier()
        self.sGlobalDeviceCPUArchitecture           = self.getCPUArchitecture()
        self.sGlobalDeviceCPUSubtype                = self.getCPUSubtype()
        self.sGlobalDeviceCPUType                   = self.mapMachineIdentifierToCPUType(sMachineId:self.sGlobalDeviceMachineIdentifier)
        
        let cpuCoresiOS                             = self.getCPUCoreCount()
        self.iGlobalDeviceCPUPhysicalCores          = cpuCoresiOS.physical
        self.iGlobalDeviceCPULogicalCores           = cpuCoresiOS.logical
    #endif

    #if targetEnvironment(simulator)
        self.self.bGlobalDeviceIsXcodeSimulator = true
    #endif

        // <<CHICKEN-TRACKS>> bGlobalDeviceOSSupportsOnDeviceAI / bGlobalDeviceHWSupportsOnDeviceAI
        // — single combined #available check covers both platforms; for an iOS binary running
        // "Designed for iPad" on Apple Silicon Mac, this correctly exercises the iOS branch (it's
        // still iOS code), not the macOS one — no branching on bGlobalProcessInfoIsiOSAppOnMac
        // needed. See the flags' declarations above for the full architecture note.
        // (bGlobalDeviceHasOnDeviceAI is NOT set here — it's a computed property, re-read live on
        // each access; see its declaration.) Hardware eligibility can only be queried via
        // SystemLanguageModel.default.availability, which itself requires the OS gate — so it's
        // computed inside the same #available branch, once, and cached just like the OS flag (a
        // device's physical chip doesn't change mid-session either).

    #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *)
        {
            self.bGlobalDeviceOSSupportsOnDeviceAI = true

            switch SystemLanguageModel.default.availability
            {
            case .available:
                self.bGlobalDeviceHWSupportsOnDeviceAI = true
            case .unavailable(let reason):
                switch reason
                {
                case .deviceNotEligible:
                    self.bGlobalDeviceHWSupportsOnDeviceAI = false
                default:
                    self.bGlobalDeviceHWSupportsOnDeviceAI = true
                }
            }
        }
        else
        {
            self.bGlobalDeviceOSSupportsOnDeviceAI     = false
            self.bGlobalDeviceHWSupportsOnDeviceAI     = false
        }
    #else
        self.bGlobalDeviceOSSupportsOnDeviceAI         = false
        self.bGlobalDeviceHWSupportsOnDeviceAI         = false
    #endif

        self.sAppCategory                           = JmXcodeBuildSettings.jmAppCategory
        self.sAppDisplayName                        = JmXcodeBuildSettings.jmAppDisplayName
        self.sAppBundleIdentifier                   = JmXcodeBuildSettings.jmAppBundleIdentifier
        self.sAppVersionAndBuildNumber              = JmXcodeBuildSettings.jmAppVersionAndBuildNumber
        self.sAppBuildUUID                          = AppGlobalInfo.getAppBuildUUID()
        self.sAppCopyright                          = JmXcodeBuildSettings.jmAppCopyright      
        self.sAppUserDefaultsFileLocation           = JmXcodeBuildSettings.getAppUserDefaultsFileLocation(bIsBootstrapInit:true)

        self.bAppIsInTheBackground                  = false

        self.updateUIDeviceOrientation()

    #if !USE_APP_LOGGING_BY_VISITOR
        // Finish any 'initialization' work:

        if (self.bGlobalInfoPostInitHasRun == false)
        {
            appLogMsg("\(sCurrMethodDisp) AppGlobalInfo Invoking 'self.runPostInitializationTasks()'...")
            self.runPostInitializationTasks()
            appLogMsg("\(sCurrMethodDisp) AppGlobalInfo Invoked  'self.runPostInitializationTasks()'...")
        }
    #endif
    
        // Exit:

    #if USE_APP_LOGGING_BY_VISITOR
        appLogMsgViaGlobalCache("\(sCurrMethodDisp) Exiting...")
    #else
        appLogMsg("\(sCurrMethodDisp) Exiting...")
    #endif

        return

    }   // End of private override init().

    public func checkIfGlobalInfoInitHasRun()->Bool
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) Invoked...")
        appLogMsg("\(sCurrMethodDisp) Exiting - 'self.bGlobalInfoInitHasRun' is [\(self.bGlobalInfoInitHasRun)]...")

        return self.bGlobalInfoInitHasRun

    }   // End of public func checkIfGlobalInfoInitHasRun()->Bool.

#if USE_APP_LOGGING_BY_VISITOR
    public func setJmAppDelegateVisitorInstance(jmAppDelegateVisitor:JmAppDelegateVisitor)
    {
        
        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"
        
    #if USE_APP_LOGGING_BY_VISITOR
        appLogMsgViaGlobalCache("\(sCurrMethodDisp) Invoked - supplied parameter 'jmAppDelegateVisitor' is [\(jmAppDelegateVisitor)]...")
    #else
        appLogMsg("\(sCurrMethodDisp) Invoked - supplied parameter 'jmAppDelegateVisitor' is [\(jmAppDelegateVisitor)]...")
    #endif

        // Set the AppDelegateVisitor instance(s)...

        jmAppGlobalInfoDelegateVisitor = jmAppDelegateVisitor
        self.jmAppDelegateVisitor      = jmAppDelegateVisitor

        // Spool <any> pre-XDGLogger (via the AppDelegateVisitor) message(s) into the Log...
        // <<CHICKEN-TRACKS>> Swift 6 follow-up (2026-07-16, VV) — snapshot under
        // lockPreXCGLoggerMessages, then use the snapshot outside the lock. See the
        // CHICKEN-TRACKS note above lockPreXCGLoggerMessages's declaration for why this drain-read
        // needs the same lock as the append sites — otherwise this is a reader racing a concurrent
        // writer on the same unprotected Array buffer.

        lockPreXCGLoggerMessages.lock()
        let listPreXCGLoggerMessagesSnapshot = listAppGlobalInfoPreXCGLoggerMessages
        lockPreXCGLoggerMessages.unlock()

        if (listPreXCGLoggerMessagesSnapshot.count > 0)
        {
            appLogMsg("")
            appLogMsg("\(sCurrMethodDisp) <<< === Spooling the JmAppDelegateVisitor.XCGLogger 'pre' Message(s) === >>>")
            appLogMsg(listPreXCGLoggerMessagesSnapshot.joined(separator:"\n"))
            appLogMsg("\(sCurrMethodDisp) <<< === Spooled  the JmAppDelegateVisitor.XCGLogger 'pre' Message(s) === >>>")
            appLogMsg("")
        }

        // Finish any 'initialization' work:

        if (self.bGlobalInfoPostInitHasRun == false)
        {
            appLogMsg("\(sCurrMethodDisp) AppGlobalInfo Invoking 'self.runPostInitializationTasks()'...")
            self.runPostInitializationTasks()
            appLogMsg("\(sCurrMethodDisp) AppGlobalInfo Invoked  'self.runPostInitializationTasks()'...")
        }
    
        // Exit:

        appLogMsg("\(sCurrMethodDisp) Exiting - 'self.jmAppDelegateVisitor' is [\(String(describing: self.jmAppDelegateVisitor))]...")
    
        return

    } // End of public func setJmAppDelegateVisitorInstance().
#endif

#if ENABLE_APP_GLOBALINFO_FOR_PARSECORE
    // <<CHICKEN-TRACKS>> Centralized ParseCore (Client) initialization 'gate' added.
    // Every 'JmAppParseCoreBkgdDataRepo*' instance calls THIS method from its own
    // 'runPostInitializationTasks()' instead of calling 'Parse.initialize(with:)' itself.
    //
    // 'AppGlobalInfo' is ALWAYS the 1st singleton referenced (before any Repo), and its
    // 'init()' synchronously calls 'self.runPostInitializationTasks()' -> 'self.initializeParseCore()'
    // before 'init()' returns, so 'bIsParseCoreInitialized' will normally already be 'true' by the
    // time any Repo reaches this method - the 'wait' below is a defensive fallback only, and should
    // NOT block in practice.  It is written as a genuine lock-protected wait (not a flag-guard) so it
    // stays correct even if that invariant is ever accidentally broken by a future refactor...

    public func ensureParseCoreIsInitialized()
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Invoked - 'self.bIsParseCoreInitialized' is [\(self.bIsParseCoreInitialized)]...")

        if (self.bIsParseCoreInitialized == true)
        {
        //  self.parseCoreInitCondition.unlock()
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Exiting - ParseCore IS initialized (before .wait()) Test #1 - 'self.bIsParseCoreInitialized' is [\(self.bIsParseCoreInitialized)]...")
            return
        }

        if (self.bHasParseCoreInitBeenCalled == false)
        {
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> AppGlobalInfo Invoking 'self.runPostInitializationTasks()'...")
            self.runPostInitializationTasks()
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> AppGlobalInfo Invoked  'self.runPostInitializationTasks()'...")
        }

        if (self.bIsParseCoreInitialized == true)
        {
        //  self.parseCoreInitCondition.unlock()
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Exiting - ParseCore IS initialized (before .wait()) Test #2 - 'self.bIsParseCoreInitialized' is [\(self.bIsParseCoreInitialized)]...")
            return
        }

        self.parseCoreInitCondition.lock()

        while (self.bIsParseCoreInitialized == false)
        {
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> ParseCore is NOT YET initialized - waiting...")
            self.parseCoreInitCondition.wait()
        }

        self.parseCoreInitCondition.unlock()

        appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Exiting - ParseCore IS initialized (after .wait()) - 'self.bIsParseCoreInitialized' is [\(self.bIsParseCoreInitialized)]...")

        return

    }   // End of public func ensureParseCoreIsInitialized().

    // <<CHICKEN-TRACKS>> The ACTUAL ParseCore (Client) initialization - moved here (05/2026) from
    // 'JmAppParseCoreBkgdDataRepo.runPostInitializationTasks()' so it only ever runs ONCE, from a
    // single, known caller ('self.runPostInitializationTasks()' below).  Sets 'bIsParseCoreInitialized'
    // to 'true' and 'broadcast()'s (NOT 'signal()' - there can be MULTIPLE waiters) on exit...

    private func initializeParseCore()
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        self.bHasParseCoreInitBeenCalled = true

        appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Invoked - 'self.bHasParseCoreInitBeenCalled is [\(self.bHasParseCoreInitBeenCalled)]...")

        // Setup the ParseCore (Client) 'configuration'...
        // --------------------------------------------------------------------------------------------------
        // ParseCore doc: -> https://docs.parseplatform.org/ios/guide/
        //
        //     let parseConfig = ParseClientConfiguration {
        //                                                 $0.applicationId = "parseAppId"
        //                                                 $0.clientKey     = "parseClientKey"
        //                                                 $0.server        = "parseServerUrlString"
        //                                                }
        //     Parse.initialize(with: parseConfig)
        // --------------------------------------------------------------------------------------------------

        // <<CHICKEN-TRACKS>> (2026-09-15) — prefer a runtime-registered override
        // ('parseCoreCredentialsProvider', declared above) over the AppGlobalInfoConfig-mirrored
        // hardcoded defaults. Also validates whatever the override returns (an App's own
        // Parse-settings manager could itself be empty/misconfigured) rather than trusting it
        // blindly — falls back to the hardcoded defaults either way if the override is missing OR
        // invalid, logging exactly which case occurred so a bad setup is never silent.

        var sResolvedScheme:String        = AppGlobalInfo.sParseCoreDefaultScheme
        var sResolvedHost:String          = AppGlobalInfo.sParseCoreDefaultHost
        var sResolvedApplicationId:String = AppGlobalInfo.sParseCoreDefaultApplicationId
        var sResolvedClientKey:String     = AppGlobalInfo.sParseCoreDefaultClientKey

        // <<CHICKEN-TRACKS>> (2026-09-15) — 'self' rebind is the standard fix for "Sending 'self'
        // risks causing data races" when 'self' (non-Sendable) is captured into a closure passed to
        // a '@escaping @MainActor () -> T' parameter (runOnMainActorSync above) - same idiom used
        // throughout the rest of this file for this exact diagnostic shape.

        nonisolated(unsafe) let unsafeSelf = self

        let providedCredentialsOptional = self.runOnMainActorSync
        { () -> (sScheme:String, sHost:String, sPath:String, sApplicationId:String, sRestApiKey:String, sClientKey:String, sMasterKey:String)? in

            return unsafeSelf.parseCoreCredentialsProvider?()

        }

        if let providedCredentials = providedCredentialsOptional
        {
            if (providedCredentials.sScheme.isEmpty        == false &&
                providedCredentials.sHost.isEmpty           == false &&
                providedCredentials.sApplicationId.isEmpty  == false &&
                (providedCredentials.sRestApiKey.isEmpty == false ||
                 providedCredentials.sClientKey.isEmpty  == false ||
                 providedCredentials.sMasterKey.isEmpty  == false))
            {
                appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Using the REGISTERED 'parseCoreCredentialsProvider' override (not the hardcoded AppGlobalInfoConfig defaults)...")

                sResolvedScheme        = providedCredentials.sScheme
                sResolvedHost          = providedCredentials.sHost
                sResolvedApplicationId = providedCredentials.sApplicationId

                // ParseCore's 'ParseClientConfiguration' has no separate REST-API-Key/Master-Key
                // slot - it wants a Client Key specifically. Prefer the real Client Key; a REST API
                // Key is the next-closest substitute (also a request-level key, unlike Master Key,
                // which is never used as a silent substitute here). If neither is set (a
                // Master-Key-only settings record — valid per ParseServerSettings' own "at least
                // one of the 3" rule, but NOT sufficient for the SDK path), leave it empty and say
                // so below rather than guessing.

                if (providedCredentials.sClientKey.isEmpty == false)
                {
                    sResolvedClientKey = providedCredentials.sClientKey
                }
                else if (providedCredentials.sRestApiKey.isEmpty == false)
                {
                    sResolvedClientKey = providedCredentials.sRestApiKey
                }
                else
                {
                    sResolvedClientKey = ""
                    appLogMsg("\(sCurrMethodDisp) <ParseCoreCredentialsProviderNoUsableClientKey> The registered override has a Master Key but no Client Key or REST API Key - ParseCore (Client) SDK calls will likely fail authentication with this configuration - Error!")
                }
            }
            else
            {
                appLogMsg("\(sCurrMethodDisp) <ParseCoreCredentialsProviderInvalid> 'parseCoreCredentialsProvider' returned incomplete/invalid credentials (missing scheme/host/applicationId, or all 3 keys empty) - falling back to the hardcoded AppGlobalInfoConfig defaults - Error!")
            }
        }
        else if (AppGlobalInfo.bAppExpectsParseCoreCredentialsProvider == true)
        {
            appLogMsg("\(sCurrMethodDisp) <ParseCoreCredentialsProviderMissing> This App declares (via AppGlobalInfoConfig.bAppExpectsParseCoreCredentialsProvider) that it registers a Parse credentials override, but 'parseCoreCredentialsProvider' was nil at ParseCore init time - falling back to the hardcoded AppGlobalInfoConfig defaults. Likely cause: the App's own @main App struct's registration property was reordered, removed, or never ran before 'jmAppDelegateVisitor' was touched - Error!")
        }

        appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Creating the ParseCore (Client) 'configuration'...")

        self.parseConfig = ParseClientConfiguration
                               {
                                   $0.applicationId = sResolvedApplicationId
                                   $0.clientKey     = sResolvedClientKey

                                   // Deliberately NOT derived from a settings record's 'path'
                                   // ('/1/classes/' - that field is for REST class-query URLs, see
                                   // ParseServerSettings.constructURL()/schemaURL, which similarly
                                   // never uses 'path' for the schema endpoint either) - ParseCore's
                                   // SDK server root is always 'scheme://host/1/', matching this
                                   // App's original hardcoded value exactly.

                                   $0.server        = "\(sResolvedScheme)://\(sResolvedHost)/1/"
                               }

        appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Passing the ParseCore (Client) 'configuration' on to ParseCore...")

        let definesObjCModule = DefinesObjCOverrides()

        // Swift automatically imports Objective-C methods with 'error:(NSError **)error' as throwing methods
        // This is the correct Swift pattern for exception handling
        do {
            try definesObjCModule.performBlockCatchingException {
                Parse.initialize(with: self.parseConfig!)
            }
        } catch {
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Objective-C exception caught - Parse has already been initialized - Exception was: \(error.localizedDescription)...")
        }

        appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Passed  the ParseCore (Client) 'configuration' on to ParseCore...")

        // Flip the flag and wake ALL waiter(s) (there can be more than one Repo waiting)...

        self.parseCoreInitCondition.lock()
        self.bIsParseCoreInitialized = true
        self.parseCoreInitCondition.broadcast()
        self.parseCoreInitCondition.unlock()

        appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Exiting - 'bIsParseCoreInitialized' is [\(self.bIsParseCoreInitialized)]...")

        return

    }   // End of private func initializeParseCore().
#endif

    private func runPostInitializationTasks()
    {
        
        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("AppGlobalInfo.\(sCurrMethodDisp) Invoked - 'self.bGlobalInfoPostInitHasRun' is [\(self.bGlobalInfoPostInitHasRun)] - 'self' is [\(self)]...")

        // Run 'post' Initialization task(s)...

        self.updateUIDeviceOrientation()
        self.displayUIDeviceInformation()

        if (self.bGlobalInfoPostInitHasRun == true)
        {
            appLogMsg("\(sCurrMethodDisp) Exiting - 'self.bGlobalInfoPostInitHasRun' is [\(self.bGlobalInfoPostInitHasRun)] - the method has already been run...")
            return
        }

        self.bGlobalInfoPostInitHasRun = true

        // Detail how the App is 'logging'...

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bIsAppLoggingByVisitor' is [\(String(describing: AppGlobalInfo.bIsAppLoggingByVisitor))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppLoggingMethod' is [\(String(describing: AppGlobalInfo.sAppLoggingMethod))]...")

    #if ENABLE_APP_GLOBALINFO_FOR_PARSECORE
        // <<CHICKEN-TRACKS>> Centralized ParseCore (Client) initialization added (05/2026).
        // This MUST run here (AppGlobalInfo is always the 1st singleton referenced) so that by the
        // time any 'JmAppParseCoreBkgdDataRepo*' instance calls 'ensureParseCoreIsInitialized()',
        // 'bIsParseCoreInitialized' is already 'true' and it returns immediately...

        if (self.bIsParseCoreInitialized == false)
        {
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Calling 'self.initializeParseCore()'...")
            self.initializeParseCore()
            appLogMsg("\(sCurrMethodDisp) <ParseCoreTrace> Called  'self.initializeParseCore()'...")
        }
    #endif

        // If we're flagged to 'test' String manipulation(s), then do so...

        if (AppGlobalInfo.bTestStringManipulations == true)
        {
            let listCharactersToRemove:[StringCleaning] = [
                                                           StringCleaning.removeAll,
                                                           StringCleaning.removeControl,
                                                           StringCleaning.removeDecomposables,
                                                           StringCleaning.removeIllegal,
                                                           StringCleaning.removeNewlines,
                                                           StringCleaning.removeNonBase,
                                                           StringCleaning.removePunctuation,
                                                           StringCleaning.removeSymbols,
                                                           StringCleaning.removeWhitespaces,
                                                           StringCleaning.removeWhitespacesAndNewlines,
                                                          ]

            appLogMsg("------------------------------------------------------------")
            appLogMsg("'listCharactersToRemove' is [\(listCharactersToRemove)]...")
            appLogMsg("------------------------------------------------------------")

            let sTest4:String  = "<LastName>, FirstName MiddleName, Jr. \r\n"
            let sTest5:String  = sTest4.removeUnwantedCharacters(charsetToRemove:listCharactersToRemove, bResultIsLowerCased:false)
            let sTest6:String  = sTest4.removeUnwantedCharacters(charsetToRemove:listCharactersToRemove, bResultIsLowerCased:true)
            let sTest7:String  = sTest4.removeUnwantedCharacters(charsetToRemove:listCharactersToRemove, sJoinCharacters:",", bResultIsLowerCased:true)
            let sTest8:String  = sTest4.removeUnwantedCharacters(charsetToRemove:listCharactersToRemove, sExtraCharacters:"<>amp", bResultIsLowerCased:true)
            let sTest9:String  = sTest4.removeUnwantedCharacters(charsetToRemove:listCharactersToRemove, sExtraCharacters:"<>amp", bResultIsLowerCased:false)
            let sTest10:String = sTest4.removeUnwantedCharacters(charsetToRemove:[StringCleaning.removeAll], bResultIsLowerCased:true)
            let sTest11:String = sTest4.removeUnwantedCharacters(charsetToRemove:[StringCleaning.removeNone], bResultIsLowerCased:false)
            let sTest12:String = sTest4.removeUnwantedCharacters(charsetToRemove:[StringCleaning.removeNone], bResultIsLowerCased:true)

            let sTest21:String = "Optional(096243EE-809D-4514-B6A6-464D6CD652CD)"
            let sTest22:String = sTest21.stripOptionalStringWrapper()
            let bTest22:Bool   = (sTest22 == "096243EE-809D-4514-B6A6-464D6CD652CD")

            appLogMsg("------------------------------------------------------------")
            appLogMsg("'sTest4'  is [\(sTest4)]...")
            appLogMsg("'sTest5'  is [\(sTest5)]  -> 'sTest4' cleaned (case-sensitive)...")
            appLogMsg("'sTest6'  is [\(sTest6)]  -> 'sTest4' cleaned (lowercased)...")
            appLogMsg("'sTest7'  is [\(sTest7)]  -> 'sTest4' cleaned (lowercased separated by ',')...")
            appLogMsg("'sTest8'  is [\(sTest8)]  -> 'sTest4' cleaned (lowercased without '<>amp')...")
            appLogMsg("'sTest9'  is [\(sTest9)]  -> 'sTest4' cleaned (case-sensitive without '<>amp')...")
            appLogMsg("'sTest10' is [\(sTest10)] -> 'sTest4' cleaned (.removeAll, lowercased)...")
            appLogMsg("'sTest11' is [\(sTest11)] -> 'sTest4' cleaned (.removeNone, case-sensitive)...")
            appLogMsg("'sTest12' is [\(sTest12)] -> 'sTest4' cleaned (.removeNone, lowercased)...")
            appLogMsg("------------------------------------------------------------")
            appLogMsg("'sTest21' is [\(sTest21)]...")
            appLogMsg("'sTest22' is [\(sTest22)] -> should be a string of '096243EE-809D-4514-B6A6-464D6CD652CD'...")
            appLogMsg("'bTest22' is [\(bTest22)] -> should be 'true'...")
            appLogMsg("------------------------------------------------------------")
        }

        // If we're flagged to 'test' Deep Copy utility, then do so...

        if (AppGlobalInfo.bTestAppDeepCopyUtility == true)
        {
            appLogMsg("------------------------------------------------------------")
            appLogMsg("Issuing the 'deep' Copy utility test(s)...")
            appLogMsg("------------------------------------------------------------")

            JmAppDeepCopyExamples.runExamples()

            appLogMsg("------------------------------------------------------------")
            appLogMsg("Issued  the 'deep' Copy utility test(s)...")
            appLogMsg("------------------------------------------------------------")
        }

    #if os(iOS)
        // For iOS, add Foreground/Background 'notification(s)' observer(s)...

        appLogMsg("\(sCurrMethodDisp) <MemPressure> <AppForegroundBackgroundDeactivate> Intermediate - Adding Foreground/Background/Deactivate 'notification(s)' observer(s)...")
        NotificationCenter.default.addObserver(self,
                                               selector:#selector(appMovedToForeground),
                                               name:    UIApplication.willEnterForegroundNotification,
                                               object:  nil)
        NotificationCenter.default.addObserver(self,
                                               selector:#selector(appMovedToBackground),
                                               name:    UIApplication.didEnterBackgroundNotification,
                                               object:  nil)
        NotificationCenter.default.addObserver(self,
                                               selector:#selector(appMovedToDeactivate),
                                               name:    UIScene.willDeactivateNotification,
                                               object:  nil)
        appLogMsg("\(sCurrMethodDisp) <MemPressure> <AppForegroundBackgroundDeactivate> Intermediate - Added  Foreground/Background/Deactivate 'notification(s)' observer(s)...")

        appLogMsg("\(sCurrMethodDisp) <MemPressure> <AppForegroundBackgroundDeactivate> Intermediate - Calling 'self.setupMemoryPressureMonitoring()'...")
        self.setupMemoryPressureMonitoring()
        appLogMsg("\(sCurrMethodDisp) <MemPressure> <AppForegroundBackgroundDeactivate> Intermediate - Called  'self.setupMemoryPressureMonitoring()'...")
    #endif

        // Exit:

        appLogMsg("\(sCurrMethodDisp) Exiting...")

        return

    }   // End of private func runPostInitializationTasks().

    // Method(s) to 'update' and 'display' Device setting(s):

    public func updateUIDeviceOrientation()
    {
        
        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

    #if USE_APP_LOGGING_BY_VISITOR
        appLogMsgViaGlobalCache("\(sCurrMethodDisp) Invoked...")
    #else
        appLogMsg("\(sCurrMethodDisp) Invoked...")
    #endif

    #if os(iOS)
        // Update the 'device' orientation:

        self.sGlobalDeviceOrientation            = "unknown"
        self.bGlobalDeviceOrientationIsPortrait  = false
        self.bGlobalDeviceOrientationIsLandscape = false
        self.bGlobalDeviceOrientationIsFlat      = false
        self.bGlobalDeviceOrientationIsInvalid   = false

        // <<CHICKEN-TRACKS>> Swift 6 migration (Section 12, NWSNexRadRadarApp2) — UIDevice.current is
        // @MainActor-isolated; this method runs nonisolated by default. Wrapped in MainActor.assumeIsolated
        // (same idiom as the init() fix above) rather than isolating the whole class.
        // <<CHICKEN-TRACKS>> Swift 6 migration follow-up — same "sending self" fix as init() above:
        // rebind self to a nonisolated(unsafe) local rather than isolating the whole class.
        // <<CHICKEN-TRACKS>> Swift 6 follow-up (2026-07-16, VV) — MainActor.assumeIsolated replaced
        // with runOnMainActorSync(); see the CHICKEN-TRACKS note above runOnMainActorSync's
        // declaration for why. Body below is unchanged.
        nonisolated(unsafe) let unsafeSelf = self
        unsafeSelf.runOnMainActorSync
        { @MainActor in
        switch(UIDevice.current.orientation)
        {
        case UIDeviceOrientation.portrait:
            unsafeSelf.sGlobalDeviceOrientation            = "portrait"
            unsafeSelf.bGlobalDeviceOrientationIsPortrait  = true
        case UIDeviceOrientation.portraitUpsideDown:
            unsafeSelf.sGlobalDeviceOrientation            = "portraitUpsideDown"
            unsafeSelf.bGlobalDeviceOrientationIsPortrait  = true
        case UIDeviceOrientation.landscapeLeft:
            unsafeSelf.sGlobalDeviceOrientation            = "landscapeLeft"
            unsafeSelf.bGlobalDeviceOrientationIsLandscape = true
        case UIDeviceOrientation.landscapeRight:
            unsafeSelf.sGlobalDeviceOrientation            = "landscapeLeft"
            unsafeSelf.bGlobalDeviceOrientationIsLandscape = true
        case UIDeviceOrientation.faceUp:
            unsafeSelf.sGlobalDeviceOrientation            = "faceUp"
            unsafeSelf.bGlobalDeviceOrientationIsFlat      = true
        case UIDeviceOrientation.faceDown:
            unsafeSelf.sGlobalDeviceOrientation            = "faceDown"
            unsafeSelf.bGlobalDeviceOrientationIsFlat      = true
        case UIDeviceOrientation.unknown:
            unsafeSelf.sGlobalDeviceOrientation            = "unknown"
            unsafeSelf.bGlobalDeviceOrientationIsInvalid   = true
        default:
            unsafeSelf.sGlobalDeviceOrientation            = "unknown"
            unsafeSelf.bGlobalDeviceOrientationIsInvalid   = true
        }
        }   // End of runOnMainActorSync { ... } (UIDevice.current.orientation read).
    #endif

        // Exit:

    #if USE_APP_LOGGING_BY_VISITOR
        appLogMsgViaGlobalCache("\(sCurrMethodDisp) Exiting...")
    #else
        appLogMsg("\(sCurrMethodDisp) Exiting...")
    #endif

        return

    }   // End of public func updateUIDeviceOrientation().

    public func displayUIDeviceInformation()
    {
        
        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) Invoked...")

        // Display the various AppGlobalInfoConfig 'settings'...

        appLogMsg("\(sCurrMethodDisp) ========== AppGlobalInfoConfig 'settings' ==========")

        AppGlobalInfoConfig.displayAppGlobalInfoConfigSettings()

        // Display the various AppGlobalInfo 'settings'...

        appLogMsg("\(sCurrMethodDisp) ========== AppGlobalInfo 'settings' ================")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.self' is [\(String(describing: self))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppId' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppId))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppVers' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppVers))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppDisp' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppDisp))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppCopyRight' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppCopyRight))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppLogFilespecMaxSize' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppLogFilespecMaxSize))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalInfoAppAutoSendCrashLog' is [\(String(describing: AppGlobalInfo.bGlobalInfoAppAutoSendCrashLog))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalInfoAppAutoSendCrashLogTesting' is [\(String(describing: AppGlobalInfo.bGlobalInfoAppAutoSendCrashLogTesting))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppLogFilespec' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppLogFilespec))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppLastGoodLogFilespec' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppLastGoodLogFilespec))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppLastCrashLogFilespec' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppLastCrashLogFilespec))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalInfoAppCrashMarkerFilespec' is [\(String(describing: AppGlobalInfo.sGlobalInfoAppCrashMarkerFilespec))]...")
                                                                                                                                                                       
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bUseApplicationShortTitle' is [\(String(describing: AppGlobalInfo.bUseApplicationShortTitle))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sApplicationTitle' is [\(String(describing: AppGlobalInfo.sApplicationTitle))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sApplicationShortTitle' is [\(String(describing: AppGlobalInfo.sApplicationShortTitle))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sHelpBasicFileExt' is [\(String(describing: AppGlobalInfo.sHelpBasicFileExt))]...")
                                                                                                                                                                       
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bIsAppLoggingByVisitor' is [\(String(describing: AppGlobalInfo.bIsAppLoggingByVisitor))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppLoggingMethod' is [\(String(describing: AppGlobalInfo.sAppLoggingMethod))]...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isUserAuthenticationAvailable' is [\(String(describing: AppGlobalInfo.isUserAuthenticationAvailable))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isUserAuthTypeAvailable' is [\(String(describing: AppGlobalInfo.isUserAuthTypeAvailable))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isEnabledParseCoreForSwift' is [\(String(describing: AppGlobalInfo.isEnabledParseCoreForSwift))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isEnabledGlobalInfoForParseCore' is [\(String(describing: AppGlobalInfo.isEnabledGlobalInfoForParseCore))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isEnabledAppIAPCapability' is [\(String(describing: AppGlobalInfo.isEnabledAppIAPCapability))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isEnabledAppAlarmCapability' is [\(String(describing: AppGlobalInfo.isEnabledAppAlarmCapability))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isEnabledAppLegacyCoreLoc2' is [\(String(describing: AppGlobalInfo.isEnabledAppLegacyCoreLoc2))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isEnabledAppDelegateExtensions' is [\(String(describing: AppGlobalInfo.isEnabledAppDelegateExtensions))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.isEnabledAppDrcBuildDistribution' is [\(String(describing: AppGlobalInfo.isEnabledAppDrcBuildDistribution))]...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppVV' is [\(String(describing: AppGlobalInfo.bInstantiateAppVV))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppVVUIKitAlerts' is [\(String(describing: AppGlobalInfo.bInstantiateAppVVUIKitAlerts))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppVMA' is [\(String(describing: AppGlobalInfo.bInstantiateAppVMA))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppObjCSwiftBridge' is [\(String(describing: AppGlobalInfo.bInstantiateAppObjCSwiftBridge))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppJmSwiftDataManager' is [\(String(describing: AppGlobalInfo.bInstantiateAppJmSwiftDataManager))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppSwiftDataManager' is [\(String(describing: AppGlobalInfo.bInstantiateAppSwiftDataManager))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppPFAdminsDataModel' is [\(String(describing: AppGlobalInfo.bInstantiateAppPFAdminsDataModel))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppMetricKitManager' is [\(String(describing: AppGlobalInfo.bInstantiateAppMetricKitManager))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppUserNotificationsManager' is [\(String(describing: AppGlobalInfo.bInstantiateAppUserNotificationsManager))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppParseCoreManager' is [\(String(describing: AppGlobalInfo.bInstantiateAppParseCoreManager))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo' is [\(String(describing: AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo2' is [\(String(describing: AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo2))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo3' is [\(String(describing: AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo3))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo4' is [\(String(describing: AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo4))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo5' is [\(String(describing: AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo5))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo6' is [\(String(describing: AppGlobalInfo.bInstantiateAppParseCoreBkgdDataRepo6))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppCoreLocationSupport' is [\(String(describing: AppGlobalInfo.bInstantiateAppCoreLocationSupport))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppCoreLocationAutoSyncSupport' is [\(String(describing: AppGlobalInfo.bInstantiateAppCoreLocationAutoSyncSupport))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppNWSWeatherModelObservable' is [\(String(describing: AppGlobalInfo.bInstantiateAppNWSWeatherModelObservable))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppMenuBarStatusBar' is [\(String(describing: AppGlobalInfo.bInstantiateAppMenuBarStatusBar))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppWindowPositionManager' is [\(String(describing: AppGlobalInfo.bInstantiateAppWindowPositionManager))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppBigTestTracking' is [\(String(describing: AppGlobalInfo.bInstantiateAppBigTestTracking))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppGoogleAdMobMobileAds' is [\(String(describing: AppGlobalInfo.bInstantiateAppGoogleAdMobMobileAds))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppGlobalMemoryOverlay' is [\(String(describing: AppGlobalInfo.bInstantiateAppGlobalMemoryOverlay))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateVVScreenCaptureOverlay' is [\(String(describing: AppGlobalInfo.bInstantiateVVScreenCaptureOverlay))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateAppiPhoneDuoHinge' is [\(String(describing: AppGlobalInfo.bInstantiateAppiPhoneDuoHinge))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bInstantiateVVAutomation' is [\(String(describing: AppGlobalInfo.bInstantiateVVAutomation))]...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.eUseLatitudeLongitudePrecision' is [\(String(describing: AppGlobalInfo.eUseLatitudeLongitudePrecision))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bAppIsADrcBuildDistribution' is [\(String(describing: AppGlobalInfo.bAppIsADrcBuildDistribution))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bAppShouldShowLogFiles' is [\(String(describing: AppGlobalInfo.bAppShouldShowLogFiles))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bEnableAppDevSwiftDataRecovery' is [\(String(describing: AppGlobalInfo.bEnableAppDevSwiftDataRecovery))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bPerformAppObjCSwiftBridgeTest' is [\(String(describing: AppGlobalInfo.bPerformAppObjCSwiftBridgeTest))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bAppMetricKitManagerSendDiagnostics' is [\(String(describing: AppGlobalInfo.bAppMetricKitManagerSendDiagnostics))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bAppMetricKitManagerSendMetrics' is [\(String(describing: AppGlobalInfo.bAppMetricKitManagerSendMetrics))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bIssueTestAppUserNotifications' is [\(String(describing: AppGlobalInfo.bIssueTestAppUserNotifications))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bIssueShortAppUserNotifications' is [\(String(describing: AppGlobalInfo.bIssueShortAppUserNotifications))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bPerformAppCoreLocationTesting' is [\(String(describing: AppGlobalInfo.bPerformAppCoreLocationTesting))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bPerformAppDevTesting' is [\(String(describing: AppGlobalInfo.bPerformAppDevTesting))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bEnableAppReleaseDownloads' is [\(String(describing: AppGlobalInfo.bEnableAppReleaseDownloads))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bEnableAppAdsPlaceholder' is [\(String(describing: AppGlobalInfo.bEnableAppAdsPlaceholder))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bEnableAppAdsTesting' is [\(String(describing: AppGlobalInfo.bEnableAppAdsTesting))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bEnableAppAdsProduction' is [\(String(describing: AppGlobalInfo.bEnableAppAdsProduction))]...")

    #if INSTANTIATE_APP_GOOGLEADMOBMOBILEADS
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.jmAppGoogleAdMobAppIdentifier' is [\(String(describing: JmXcodeBuildSettings.jmAppGoogleAdMobAppIdentifier))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAdSenseAppAdsTesting' is [\(String(describing: AppGlobalInfo.sAdSenseAppAdsTesting))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAdSenseAppAdsProduction' is [\(String(describing: AppGlobalInfo.sAdSenseAppAdsProduction))]...")
    #endif

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bEnableAppRevenueCatTesting' is [\(String(describing: AppGlobalInfo.bEnableAppRevenueCatTesting))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bEnableAppRevenueCatProduction' is [\(String(describing: AppGlobalInfo.bEnableAppRevenueCatProduction))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bTestStringManipulations' is [\(String(describing: AppGlobalInfo.bTestStringManipulations))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bTestAppBigTestTracking1' is [\(String(describing: AppGlobalInfo.bTestAppBigTestTracking1))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bTestAppBigTestTracking2' is [\(String(describing: AppGlobalInfo.bTestAppBigTestTracking2))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppUploadNotifyFrom' is [\(String(describing: AppGlobalInfo.sAppUploadNotifyFrom))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iAlertViaSwiftUITimeout' is #(\(String(describing: AppGlobalInfo.iAlertViaSwiftUITimeout)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iAlertViaUIKitTimeout' is #(\(String(describing: AppGlobalInfo.iAlertViaUIKitTimeout)))...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalInfoInitHasRun' is [\(String(describing: self.bGlobalInfoInitHasRun))]...")
    #if ENABLE_APP_GLOBALINFO_FOR_PARSECORE
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bIsParseCoreInitialized' is [\(String(describing: self.bIsParseCoreInitialized))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bHasParseCoreInitBeenCalled' is [\(String(describing: self.bHasParseCoreInitBeenCalled))]...")
    #endif
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.tiGlobalAppStartTime' is (\(String(describing: self.tiGlobalAppStartTime)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.dblGlobalAppUptime' is (\(String(describing: self.dblGlobalAppUptime)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalAppUptime' is [\(String(describing: self.sGlobalAppUptime))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalSystemUptime' is [\(String(describing: self.sGlobalSystemUptime))]...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoSystemUptime' is [\(String(describing: self.sGlobalProcessInfoSystemUptime))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoOSVersion' is [\(String(describing: self.sGlobalProcessInfoOSVersion))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoHostName' is [\(String(describing: self.sGlobalProcessInfoHostName))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoSystemName' is [\(String(describing: self.sGlobalProcessInfoSystemName))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoSystemVersion' is [\(String(describing: self.sGlobalProcessInfoSystemVersion))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoProcessorCount' is [\(String(describing: self.sGlobalProcessInfoProcessorCount))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoProcessorCountActive' is [\(String(describing: self.sGlobalProcessInfoProcessorCountActive))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoPhysicalMemory' is [\(String(describing: self.sGlobalProcessInfoPhysicalMemory))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoProcessIdentifier' is [\(String(describing: self.sGlobalProcessInfoProcessIdentifier))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoProcessName' is [\(String(describing: self.sGlobalProcessInfoProcessName))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalProcessInfoIsiOSAppOnMac' is [\(String(describing: self.bGlobalProcessInfoIsiOSAppOnMac))]...")

    #if os(macOS)
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoMacOSUserName' is [\(String(describing: self.sGlobalProcessInfoMacOSUserName))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalProcessInfoMacOSFullUserName' is [\(String(describing: self.sGlobalProcessInfoMacOSFullUserName))]...")
    #endif

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iGlobalDeviceType' is (\(String(describing: self.iGlobalDeviceType)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceType' is [\(String(describing: self.sGlobalDeviceType))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceIsMac' is [\(String(describing: self.bGlobalDeviceIsMac))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceIsIPad' is [\(String(describing: self.bGlobalDeviceIsIPad))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceIsIPhone' is [\(String(describing: self.bGlobalDeviceIsIPhone))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceIsAppleWatch' is [\(String(describing: self.bGlobalDeviceIsAppleWatch))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceIsXcodeSimulator' is [\(String(describing: self.bGlobalDeviceIsXcodeSimulator))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceOSSupportsOnDeviceAI' is [\(String(describing: self.bGlobalDeviceOSSupportsOnDeviceAI))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceHWSupportsOnDeviceAI' is [\(String(describing: self.bGlobalDeviceHWSupportsOnDeviceAI))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceHasOnDeviceAI' is [\(String(describing: self.bGlobalDeviceHasOnDeviceAI))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.cgfGlobalDeviceImageSizeForQR' is (\(String(describing: self.cgfGlobalDeviceImageSizeForQR)))...")
        
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceName' is [\(String(describing: self.sGlobalDeviceName))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceSystemName' is [\(String(describing: self.sGlobalDeviceSystemName))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceSystemVersion' is [\(String(describing: self.sGlobalDeviceSystemVersion))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceModel' is [\(String(describing: self.sGlobalDeviceModel))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceLocalizedModel' is [\(String(describing: self.sGlobalDeviceLocalizedModel))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceModel' is [\(String(describing: self.sGlobalDeviceModel))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceLocalizedModel' is [\(String(describing: self.sGlobalDeviceLocalizedModel))]...")
        
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceMachineIdentifier' is [\(String(describing: self.sGlobalDeviceMachineIdentifier))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceCPUType' is [\(String(describing: self.sGlobalDeviceCPUType))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceCPUArchitecture' is [\(String(describing: self.sGlobalDeviceCPUArchitecture))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceCPUSubtype' is [\(String(describing: self.sGlobalDeviceCPUSubtype))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iGlobalDeviceCPUPhysicalCores' is (\(String(describing: self.iGlobalDeviceCPUPhysicalCores)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iGlobalDeviceCPULogicalCores' is (\(String(describing: self.iGlobalDeviceCPULogicalCores)))...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.uuidGlobalDeviceIdForVendor' is [\(String(describing: self.uuidGlobalDeviceIdForVendor))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceUniqueId' is [\(String(describing: self.sGlobalDeviceUniqueId))]...")
        
    #if os(iOS)
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.idiomGlobalDeviceUserInterfaceIdiom' is (\(String(describing: self.idiomGlobalDeviceUserInterfaceIdiom)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iGlobalDeviceUserInterfaceIdiom' is (\(String(describing: self.iGlobalDeviceUserInterfaceIdiom)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.fGlobalDeviceCurrentBatteryLevel' is (\(String(describing: self.fGlobalDeviceCurrentBatteryLevel)))...")
    #endif
        
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.fGlobalDeviceScreenSizeWidth' is (\(String(describing: self.fGlobalDeviceScreenSizeWidth)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.fGlobalDeviceScreenSizeHeight' is (\(String(describing: self.fGlobalDeviceScreenSizeHeight)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iGlobalDeviceScreenSizeScale' is (\(String(describing: self.iGlobalDeviceScreenSizeScale)))...")

    #if os(iOS)
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalDeviceOrientation' is [\(String(describing: self.sGlobalDeviceOrientation))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceOrientationIsPortrait' is [\(String(describing: self.bGlobalDeviceOrientationIsPortrait))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceOrientationIsLandscape' is [\(String(describing: self.bGlobalDeviceOrientationIsLandscape))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceOrientationIsFlat' is [\(String(describing: self.bGlobalDeviceOrientationIsFlat))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalDeviceOrientationIsInvalid' is [\(String(describing: self.bGlobalDeviceOrientationIsInvalid))]...")
    #endif

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.iGlobalAuthType' is (\(String(describing: self.iGlobalAuthType)))...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sGlobalAuthType' is [\(String(describing: self.sGlobalAuthType))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalAuthTypeIsUndefined' is [\(String(describing: self.bGlobalAuthTypeIsUndefined))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalAuthTypeIsUser' is [\(String(describing: self.bGlobalAuthTypeIsUser))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalAuthTypeIsPatient' is [\(String(describing: self.bGlobalAuthTypeIsPatient))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalAuthTypeIsTherapist' is [\(String(describing: self.bGlobalAuthTypeIsTherapist))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalAuthTypeIsOffice' is [\(String(describing: self.bGlobalAuthTypeIsOffice))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bGlobalAuthTypeIsDev' is [\(String(describing: self.bGlobalAuthTypeIsDev))]...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppCategory' is [\(String(describing: self.sAppCategory))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppDisplayName' is [\(String(describing: self.sAppDisplayName))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppBundleIdentifier' is [\(String(describing: self.sAppBundleIdentifier))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppVersionAndBuildNumber' is [\(String(describing: self.sAppVersionAndBuildNumber))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppBuildUUID' is [\(String(describing: self.sAppBuildUUID))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppCopyright' is [\(String(describing: self.sAppCopyright))]...")
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.sAppUserDefaultsFileLocation' is [\(String(describing: self.sAppUserDefaultsFileLocation))]...")

        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.bAppIsInTheBackground' is [\(String(describing: self.bAppIsInTheBackground))]...")

    #if USE_APP_LOGGING_BY_VISITOR
        lockPreXCGLoggerMessages.lock()
        let cPreXCGLoggerMessagesSnapshot = listAppGlobalInfoPreXCGLoggerMessages.count
        lockPreXCGLoggerMessages.unlock()
        appLogMsg("\(sCurrMethodDisp) 'AppGlobalInfo.listAppGlobalInfoPreXCGLoggerMessages' has (\(cPreXCGLoggerMessagesSnapshot)) message(s)...")
    #endif

    #if ENABLE_APP_IAP_CAPABILITY
        // Display the various AppGlobalInfoConfigIAP 'settings'...

        appLogMsg("\(sCurrMethodDisp) ========== AppGlobalInfoConfigIAP 'settings' ==========")

        let appGlobalInfoConfigIAP:AppGlobalInfoConfigIAP = AppGlobalInfoConfigIAP.appGlobalInfoConfigIAP

        appGlobalInfoConfigIAP.displayAppGlobalInfoConfigIAPSettings()
    #endif

        appLogMsg("\(sCurrMethodDisp) =======================================================")

        // Exit:

        appLogMsg("\(sCurrMethodDisp) Exiting...")

        return

    }   // End of public func displayUIDeviceInformation().

    // MARK: Authentication...

    func setAppAuthType(iGlobalAuthType:AppGlobalAuthType = AppGlobalAuthType.appGlobalAuthTypeUndefined)
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"
        
        appLogMsg("\(sCurrMethodDisp) Invoked...")
        
        // Finish the App 'auth' (authentication) setup...
        
        self.iGlobalAuthType            = iGlobalAuthType
        self.sGlobalAuthType            = "-unknown-"
        self.bGlobalAuthTypeIsUndefined = false
        self.bGlobalAuthTypeIsUser      = false
        self.bGlobalAuthTypeIsPatient   = false
        self.bGlobalAuthTypeIsTherapist = false
        self.bGlobalAuthTypeIsOffice    = false
        self.bGlobalAuthTypeIsDev       = false

        switch (iGlobalAuthType)
        {
        case AppGlobalAuthType.appGlobalAuthTypeUndefined:
            self.sGlobalAuthType            = "Undefined"
            self.bGlobalAuthTypeIsUndefined = true
        case AppGlobalAuthType.appGlobalAuthTypeUser:
            self.sGlobalAuthType            = "User"
            self.bGlobalAuthTypeIsUser      = true
        case AppGlobalAuthType.appGlobalAuthTypePatient:
            self.sGlobalAuthType            = "Patient"
            self.bGlobalAuthTypeIsPatient   = true
        case AppGlobalAuthType.appGlobalAuthTypeTherapist:
            self.sGlobalAuthType            = "Therapist"
            self.bGlobalAuthTypeIsTherapist = true
        case AppGlobalAuthType.appGlobalAuthTypeOffice:
            self.sGlobalAuthType            = "Office"
            self.bGlobalAuthTypeIsOffice    = true
        case AppGlobalAuthType.appGlobalAuthTypeDev:
            self.sGlobalAuthType            = "Dev"
            self.bGlobalAuthTypeIsDev       = true
        }

        // Exit...
        
        appLogMsg("\(sCurrMethodDisp) Exiting...")
        
        return

    }   // End of func setAppAuthType(iGlobalAuthType:AppGlobalAuthType = AppGlobalAuthType.appGlobalAuthTypeUndefined).

    // MARK: Foreground/Background 'state' setting...

#if os(iOS)
    @objc func appMovedToForeground()
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> Invoked...")

        self.setAppInForeground()

    // <<CHICKEN-TRACKS>> (11/10/2026) v1.8001 - gate was INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT; the list can change from the LOCAL duplicate pass too,
    //                    so this refresh now follows the module being present (CoreLocation support), not Sashido...
//  #if INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT
    #if INSTANTIATE_APP_CORELOCATIONSUPPORT
        // Refresh the CLRequestGoodItem list from SwiftData so the UI reflects
        // any items upserted during the background sync step.
        // This is a read-only fetch+sort on the observable - no network, no writes.

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Dispatching 'CLRequestGoodModelObservable.clRequestGoodModelObservable.generateCLRequestGoodItemsList()' onto MainActor...")

        // 'generateCLRequestGoodItemsList()' is @MainActor-isolated so dispatch via Task...

        Task
        { @MainActor in

            CLRequestGoodModelObservable.clRequestGoodModelObservable.generateCLRequestGoodItemsList()

            appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Called  'CLRequestGoodModelObservable.clRequestGoodModelObservable.generateCLRequestGoodItemsList()' on MainActor...")

        }

    #endif

        // Exit...
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Exiting...")
        
        return
        
    }   // End of func appMovedToForeground().

    @objc func appMovedToBackground()
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Invoked...")

        self.setAppInBackground()

    // <<CHICKEN-TRACKS>> (11/10/2026) v1.8001 - gate was INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT; the module is now ACTIVE in every App that has CoreLocation support
    //                    (local duplicate pass everywhere; the Sashido steps inside it exist only in VV/VMA, decided by the module itself)...
//    #if INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT
    #if INSTANTIATE_APP_CORELOCATIONSUPPORT
        // Trigger one step of the CLLocation auto-sync cycle.
        // Runs inside a UIApplication background task so iOS grants ~30 seconds
        // after backgrounding.  currentAutoSyncStep is persisted in @AppStorage
        // so an interrupted cycle resumes on the next background entry.

        // <<CHICKEN-TRACKS>> (11/04/2026) - a real backgrounding has its own trigger (below): drop any pending debounced 'inactive' step so the
        //                    same backgrounding cannot also run a second step 5 seconds later...

        JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.cancelInactiveSyncTrigger()

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Calling 'JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.triggerBackgroundSyncStep()'...")
        JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.triggerBackgroundSyncStep()
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Called  'JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.triggerBackgroundSyncStep()'...")
    #endif

        // Exit...
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Exiting...")
        
        return
        
    }   // End of func appMovedToBackground().

    @objc func appMovedToDeactivate()
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Invoked...")

        self.setAppWillDeactivate()

    // <<CHICKEN-TRACKS>> (11/10/2026) v1.8001 - gate was INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT; the module is now ACTIVE in every App that has CoreLocation support
    //                    (local duplicate pass everywhere; the Sashido steps inside it exist only in VV/VMA, decided by the module itself)...
//    #if INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT
    #if INSTANTIATE_APP_CORELOCATIONSUPPORT
        // <<CHICKEN-TRACKS>> (11/04/2026) - debounced 'inactive' trigger for the CLLocation auto-sync cycle: if the App is STILL inactive after
        //                    'JmAppAutoSyncCLLocModels.dblInactiveTriggerDelaySeconds', one cycle step is run (an iPad in windowed multitasking
        //                    mode goes inactive but often never backgrounds). Cancelled by 'setAppInForeground()' / 'appMovedToBackground()'.

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <InactiveTrigger> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Calling 'JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.scheduleInactiveSyncTrigger()'...")
        JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.scheduleInactiveSyncTrigger()
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <InactiveTrigger> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Called  'JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.scheduleInactiveSyncTrigger()'...")
    #endif

        // Exit...

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Exiting...")
        
        return
        
    }   // End of func appMovedToBackground().

    private func setupMemoryPressureMonitoring()
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> Invoked...")

        // Build a GCD memory pressure source that monitors both '.warning' and '.critical'
        // pressure levels.  We hold a strong reference in 'self.dispatchSourceMemoryPressure'
        // so ARC does not release the source after this method returns.
        //
        // '.warning'  - early signal; jetsam kill is *possible*.
        //               We write 'AppMemPressureWarningMarker.txt' alongside the existing
        //               crash marker so the next launch can qualify a crash-marker hit as a
        //               probable jetsam kill rather than a real crash.
        //
        // '.critical' - jetsam kill is *imminent* (milliseconds away).
        //               We upgrade to 'AppMemPressureCriticalMarker.txt'.  Handler MUST be
        //               extremely fast — NO network, NO SwiftData, NO blocking I/O.
        //
        // Both companion markers are cleaned up on normal termination
        // (performAppDelegateVisitorTerminatingCrashLogic) and on the next foreground
        // restore (performAppDelegateVisitorStartupCrashLogic)...

        let source = DispatchSource.makeMemoryPressureSource(eventMask:[.warning, .critical],
                                                             queue:    .main)

        source.setEventHandler
        { [weak self] in

            guard let self = self 
            else 
            {
                return
            }

            let event:DispatchSource.MemoryPressureEvent = source.mask

            if (event.contains(.critical))
            {
                appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> <<< CRITICAL Memory Pressure event - jetsam kill is IMMINENT >>>")

            #if USE_APP_LOGGING_BY_VISITOR
                if (self.jmAppDelegateVisitor != nil)
                {
                    appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> Intermediate - Calling 'self.jmAppDelegateVisitor?.performAppDelegateVisitorMemoryPressureCriticalLogic()'...")
                    self.jmAppDelegateVisitor?.performAppDelegateVisitorMemoryPressureCriticalLogic()
                    appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> Intermediate - Called  'self.jmAppDelegateVisitor?.performAppDelegateVisitorMemoryPressureCriticalLogic()'...")
                }
            #endif
            }
            else if (event.contains(.warning))
            {
                appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> <<< WARNING Memory Pressure event - jetsam kill is possible >>>")

            #if USE_APP_LOGGING_BY_VISITOR
                if (self.jmAppDelegateVisitor != nil)
                {
                    appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> Intermediate - Calling 'self.jmAppDelegateVisitor?.performAppDelegateVisitorMemoryPressureWarningLogic()'...")
                    self.jmAppDelegateVisitor?.performAppDelegateVisitorMemoryPressureWarningLogic()
                    appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> Intermediate - Called  'self.jmAppDelegateVisitor?.performAppDelegateVisitorMemoryPressureWarningLogic()'...")
                }
            #endif
            }

        }

        source.resume()
        self.dispatchSourceMemoryPressure = source

        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <MemPressure> Exiting - GCD Memory Pressure source is active and retained...")
        return

    }   // End of private func setupMemoryPressureMonitoring().
#endif

    func setAppInForeground()
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Invoked...")
        
        // Finish setting the App in the Foreground 'state'...

        self.bAppIsInTheBackground = false

    // <<CHICKEN-TRACKS>> (11/10/2026) v1.8001 - gate was INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT; the module is now ACTIVE in every App that has CoreLocation support
    //                    (local duplicate pass everywhere; the Sashido steps inside it exist only in VV/VMA, decided by the module itself)...
//    #if os(iOS) && INSTANTIATE_APP_CORELOCATIONAUTOSYNCSUPPORT
    #if os(iOS) && INSTANTIATE_APP_CORELOCATIONSUPPORT
        // <<CHICKEN-TRACKS>> (11/04/2026) - the App is active again: drop any pending debounced 'inactive' auto-sync step...

        JmAppAutoSyncCLLocModels.jmAppAutoSyncCLLocModels.cancelInactiveSyncTrigger()
    #endif

    #if USE_APP_LOGGING_BY_VISITOR
        if (jmAppGlobalInfoDelegateVisitor != nil)
        {
            // When we go into the Foreground, we make sure the CRASH Marker File is in place...

            appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Calling 'self.performAppDelegateVisitorStartupCrashLogic(false, bForegroundRestore:true)'...")
            jmAppGlobalInfoDelegateVisitor?.performAppDelegateVisitorStartupCrashLogic(false, bForegroundRestore:true)
            appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Called  'self.performAppDelegateVisitorStartupCrashLogic(false, bForegroundRestore:true)'...")
        }
    #endif

        // Exit...
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Exiting...")
        
        return
        
    }   // End of func setAppInForeground().

    func setAppInBackground()
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Invoked...")
        
        // Finish setting the App in the Background 'state'...

        self.bAppIsInTheBackground = true

    #if USE_APP_LOGGING_BY_VISITOR
        if (jmAppGlobalInfoDelegateVisitor != nil)
        {
            // When we go into the Background, we make sure the CRASH Marker File is NOT in place (we can be removed without warning)...

            appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Calling 'self.performAppDelegateVisitorTerminatingCrashLogic()'...")
            jmAppGlobalInfoDelegateVisitor?.performAppDelegateVisitorTerminatingCrashLogic()
            appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - Called  'self.performAppDelegateVisitorTerminatingCrashLogic()'...")
        }
    #endif

        // Exit...
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Exiting...")
        
        return
        
    }   // End of func setAppInBackground().

    func setAppWillDeactivate()
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Invoked...")
        
        // Finish setting the App in the Background 'state'...

        self.bAppIsInTheBackground = true

    #if USE_APP_LOGGING_BY_VISITOR
        if (jmAppGlobalInfoDelegateVisitor != nil)
        {
            // When we go into Deacrtivate, we make sure the CRASH Marker File is NOT in place (we can be removed without warning)...
  
            appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - (We should be)   Calling 'self.performAppDelegateVisitorTerminatingCrashLogic()'...")
        // NOTE: --- Blocked until we know if we're getting this Notification or not... 
        //  jmAppGlobalInfoDelegateVisitor?.performAppDelegateVisitorTerminatingCrashLogic()
            appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> <AppBGTasks> <AutoSyncCLLocs> Intermediate - (We should have) Called  'self.performAppDelegateVisitorTerminatingCrashLogic()'...")
        }
    #endif

        // Exit...
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Exiting...")
        
        return
        
    }   // End of func setAppInBackground().

    // <<CHICKEN-TRACKS>> (2026-09-29, iPhone Duo prep, agreed with Daryl before coding; re-applied 2026-10-02) —
    // this is the ONLY writer of 'eGlobalFoldHingeStatus'/'dblGlobalFoldHingeAngleDegrees'/
    // 'bGlobalDeviceIsFoldable'. Unlike 'setAppInForeground()'/'setAppInBackground()' above (driven by THIS
    // class's own NotificationCenter observers), iOS has no screen/device-level API for fold/hinge state - it's
    // delivered only to a live View. The caller (the 'AppFoldStateObservable' singleton) MUST call this BEFORE
    // touching any of its own '@Published' properties, so every non-View reader of this singleton (this class's
    // own CHICKEN-TRACKS above counts ~18+ such consuming files) sees this value updated no later than any
    // View/Combine fanout the same hinge event triggers - never later.

    func setFoldHingeState(status:AppGlobalFoldHingeStatus, angleDegrees:Double)
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        appLogMsg("\(sCurrMethodDisp) <AppFoldHinge> Invoked - status:[\(status)] angleDegrees:[\(angleDegrees)]...")

        self.eGlobalFoldHingeStatus         = status
        self.dblGlobalFoldHingeAngleDegrees = angleDegrees

        if (status != .appGlobalFoldHingeStatusUndefined)
        {
            // Any REAL status at all means this hardware has a hinge - latch it, once, for the life
            // of the process (see the property's own CHICKEN-TRACKS above)...

            self.bGlobalDeviceIsFoldable = true
        }

        // Exit...

        appLogMsg("\(sCurrMethodDisp) <AppFoldHinge> Exiting...")

        return

    }   // End of func setFoldHingeState(status:AppGlobalFoldHingeStatus, angleDegrees:Double).

    @objc func checkAppInForegroundOrBackground()->Bool
    {

        let sCurrMethod:String     = #function;
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Invoked...")
        
        // Set the App in the Foreground/Background 'state'...
        
#if os(macOS)
        // Main app code

        let stateForegroundBackground = true
        self.setAppInForeground()
#endif
#if os(iOS)
    #if APP_EXTENSION
        // Extension code - UIApplication.shared is unavailable

        let stateForegroundBackground = UIApplication.State.active
    #else
        // Main app code

        // <<CHICKEN-TRACKS>> Swift 6 migration (Section 12, NWSNexRadRadarApp2) — UIApplication.shared
        // is @MainActor-isolated; this @objc method runs nonisolated by default but is only ever called
        // from app/scene lifecycle delegate methods, which UIKit guarantees deliver on the main thread.
        // Wrapped in MainActor.assumeIsolated rather than isolating the whole class.
        // <<CHICKEN-TRACKS>> Swift 6 follow-up (2026-07-16, VV) — MainActor.assumeIsolated replaced
        // with runOnMainActorSync(); see the CHICKEN-TRACKS note above runOnMainActorSync's
        // declaration for why.
        let stateForegroundBackground = self.runOnMainActorSync { @MainActor in UIApplication.shared.applicationState }
    //  let stateForegroundBackground = MainActor.assumeIsolated { UIApplication.shared.applicationState }
    //  let stateForegroundBackground = UIApplication.shared.applicationState
    #endif

        switch stateForegroundBackground 
        {
        case .active:
            self.setAppInForeground()
        case .inactive:
        //  self.setAppInBackground()
            break
        case .background:
            self.setAppInBackground()
        @unknown default:
            break
        }
#endif

        // Exit...
        
        appLogMsg("\(sCurrMethodDisp) <AppForegroundBackgroundDeactivate> <VisitorCrashLogic> Exiting - 'self.bAppIsInTheBackground' is [\(self.bAppIsInTheBackground)]...")
        
        return self.bAppIsInTheBackground
        
    }   // End of @objc func checkAppInForegroundOrBackground()->Bool.

    // ------------------------------------------------------------------------------------------------------
    // MARK: CPU/Device Detection Methods (cross-platform)
    // ------------------------------------------------------------------------------------------------------

    // <<CHICKEN-TRACKS>> 10/01/2026 - Returns the LC_UUID of the MAIN executable image (dyld image index 0 is
    // always the main executable) as an uppercase, dashed UUID string - the same form 'dwarfdump --uuid' prints
    // for the matching dSYM. Foundation/MachO only (no logging inside) so it is safe to call very early in launch.
    // Returns "-unknown-" if the header or an LC_UUID load command cannot be found.

    public static func getAppBuildUUID()->String
    {

        guard let ptrHeader = _dyld_get_image_header(0)
        else
        {
            return "-unknown-"
        }

        guard (ptrHeader.pointee.magic == MH_MAGIC_64)
        else
        {
            return "-unknown-"
        }

        let cLoadCommands:Int           = Int(ptrHeader.pointee.ncmds)
        var ptrCommand:UnsafeRawPointer = UnsafeRawPointer(ptrHeader).advanced(by:MemoryLayout<mach_header_64>.size)

        for _ in 0..<cLoadCommands
        {
            let loadCommand:load_command = ptrCommand.load(as:load_command.self)

            if (loadCommand.cmd == UInt32(LC_UUID))
            {
                let uuidCommand:uuid_command = ptrCommand.load(as:uuid_command.self)

                return UUID(uuid:uuidCommand.uuid).uuidString
            }

            ptrCommand = ptrCommand.advanced(by:Int(loadCommand.cmdsize))
        }

        return "-unknown-"

    }   // End of public static func getAppBuildUUID()->String.

    private func getDeviceMachineIdentifier()->String
    {

        var size:Int = 0

        sysctlbyname("hw.machine", nil, &size, nil, 0)

        var machine = [CChar](repeating:0, count:size)
        let result  = sysctlbyname("hw.machine", &machine, &size, nil, 0)
        
        if (result == 0)
        {
            return String(cString:machine)
        }
        
        return "-unknown-"
        
    }   // End of private func getDeviceMachineIdentifier()->String.

    private func getCPUArchitecture()->String
    {

        var size:Int           = 0
        var cputype:cpu_type_t = 0
        size                   = MemoryLayout<cpu_type_t>.size
        let result             = sysctlbyname("hw.cputype", &cputype, &size, nil, 0)
        
        if (result == 0)
        {
            switch cputype
            {
            case CPU_TYPE_ARM64:
                return "ARM64"
            case CPU_TYPE_X86_64:
                return "X86_64"
            default:
                return "Type-\(cputype)"
            }
        }
        
        return "-unknown-"
        
    }   // End of private func getCPUArchitecture()->String.

    private func getCPUSubtype()->String
    {

        var size:Int                 = 0
        var cpusubtype:cpu_subtype_t = 0
        size                         = MemoryLayout<cpu_subtype_t>.size
        let result                   = sysctlbyname("hw.cpusubtype", &cpusubtype, &size, nil, 0)
        
        if (result == 0)
        {
            // ARM64E is subtype 2, ARM64 is subtype 0...

            if (cpusubtype == 2)
            {
                return "ARM64E"
            }
            else
            {
                return "Subtype-\(cpusubtype)"
            }
        }
        
        return "-unknown-"
        
    }   // End of private func getCPUSubtype()->String.

    private func getCPUCoreCount()->(physical:Int, logical:Int)
    {

        var physicalCores:Int = 0
        var logicalCores:Int  = 0
        var size:Int          = MemoryLayout<Int>.size
        
        // Get physical cores (performance cores)...

        let result1 = sysctlbyname("hw.perflevel0.physicalcpu", &physicalCores, &size, nil, 0)
        
        // Get logical cores (total processing units)...

        let result2 = sysctlbyname("hw.ncpu", &logicalCores, &size, nil, 0)
        
        // Fallback: if physical core query fails, use processor count from ProcessInfo...

        if (result1 != 0)
        {
            physicalCores = ProcessInfo.processInfo.processorCount
        }
        
        if (result2 != 0)
        {
            logicalCores = ProcessInfo.processInfo.activeProcessorCount
        }
        
        return (physical:physicalCores, logical:logicalCores)
        
    }   // End of private func getCPUCoreCount()->(physical:Int, logical:Int).

#if os(macOS)
    // <<CHICKEN-TRACKS>> (11/10/2026) Mac hardware UUID ('IOPlatformUUID' on 'IOPlatformExpertDevice') - hardware-bound, same in every App, not carried by a clone.

    private func getMacHardwareUUID()->String
    {
        // <<CHICKEN-TRACKS>> This file has no 'import JmEntityInfo' - uses its own hand-typed preamble, same as every other method here.

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "AppGlobalInfo.\(AppGlobalInfo.sGlobalInfoAppDisp)'"+sCurrMethod+"':"

        let ioService:io_service_t = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPlatformExpertDevice"))

        if (ioService == 0)
        {
            appLogMsg("\(sCurrMethodDisp) Exiting - 'IOPlatformExpertDevice' service not found - returning '-unknown-'...")
            return "-unknown-"
        }

        defer { IOObjectRelease(ioService) }

        if let sHardwareUUID:String = IORegistryEntryCreateCFProperty(ioService, "IOPlatformUUID" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? String
        {
            appLogMsg("\(sCurrMethodDisp) Exiting with the hardware UUID of [\(sHardwareUUID)]...")
            return sHardwareUUID
        }

        appLogMsg("\(sCurrMethodDisp) Exiting - 'IOPlatformUUID' property not available - returning '-unknown-'...")
        return "-unknown-"

    }   // End of private func getMacHardwareUUID()->String.
#endif

    private func mapMachineIdentifierToCPUType(sMachineId:String)->String
    {

        // Comprehensive mapping of device identifiers to CPU types
        // Works for both iOS devices and Macs:
        
        // iPad Pro models with M-series chips...

        let ipadProM4Models = ["iPad14,5", "iPad14,6", "iPad14,7", "iPad14,8",          // 11" & 13" M4 (2024)
                               "iPad16,3", "iPad16,4", "iPad16,5", "iPad16,6"]          // M4 variants
        let ipadProM2Models = ["iPad14,3", "iPad14,4"]                                  // 11" & 12.9" M2 (2022)
        let ipadProM1Models = ["iPad13,4", "iPad13,5", "iPad13,6", "iPad13,7",          // 11" & 12.9" M1 (2021)
                               "iPad13,8", "iPad13,9", "iPad13,10", "iPad13,11"]
        
        // iPad Air with M-series chips...

        let ipadAirM2Models = ["iPad14,8", "iPad14,9", "iPad14,10", "iPad14,11"]        // Air M2 (2024)
        let ipadAirM1Models = ["iPad13,16", "iPad13,17"]                                // Air M1 (2022)
        
        // iPhone models (A-series chips)...

        let iphone16Models = ["iPhone17,1", "iPhone17,2", "iPhone17,3", "iPhone17,4"]   // A18 series (2024)
        let iphone15ProModels = ["iPhone16,1", "iPhone16,2"]                            // A17 Pro (2023)
        let iphone15Models = ["iPhone15,4", "iPhone15,5"]                               // A16 (2023)
        let iphone14ProModels = ["iPhone15,2", "iPhone15,3"]                            // A16 (2022)
        let iphone14Models = ["iPhone14,7", "iPhone14,8"]                               // A15 (2022)
        let iphone13Models = ["iPhone14,2", "iPhone14,3", "iPhone14,4", "iPhone14,5"]   // A15 (2021)
        
        // Check against each group...

        if (ipadProM4Models.contains(sMachineId))   { return "Apple M4" }
        if (ipadProM2Models.contains(sMachineId))   { return "Apple M2" }
        if (ipadProM1Models.contains(sMachineId))   { return "Apple M1" }
        if (ipadAirM2Models.contains(sMachineId))   { return "Apple M2" }
        if (ipadAirM1Models.contains(sMachineId))   { return "Apple M1" }
        
        if (iphone16Models.contains(sMachineId))    { return "Apple A18" }
        if (iphone15ProModels.contains(sMachineId)) { return "Apple A17 Pro" }
        if (iphone15Models.contains(sMachineId))    { return "Apple A16" }
        if (iphone14ProModels.contains(sMachineId)) { return "Apple A16" }
        if (iphone14Models.contains(sMachineId))    { return "Apple A15" }
        if (iphone13Models.contains(sMachineId))    { return "Apple A15" }
        
        // Mac detection (for both macOS apps and Catalyst apps)...

        if (sMachineId.hasPrefix("Mac"))
        {
            // M5 Macs (2025)
            if (sMachineId.contains("Mac16"))       { return "Apple M5" }
            // M4 Macs (2024)
            if (sMachineId.contains("Mac15"))       { return "Apple M4" }
            // M3 Macs (2023)
            if (sMachineId.contains("Mac14"))       { return "Apple M3" }
            // M2 Macs (2022)
            if (sMachineId.contains("Mac13"))       { return "Apple M2" }
            // M1 Macs (2020-2021)
            if (sMachineId.contains("Mac12"))       { return "Apple M1" }
            // Intel Macs
            if (sMachineId.contains("Mac11") || 
                sMachineId.contains("Mac10") ||
                sMachineId.contains("MacBook"))     { return "Intel" }
        }
        
        // If no match found, return generic info...

        return "Unknown (\(sMachineId))"
        
    }   // End of private func mapMachineIdentifierToCPUType(sMachineId:String)->String.

}   // End of public class AppGlobalInfo:NSObject.

