//
//  StatsigHelper.swift
//  StatsigHelper
//
//  Created by chai chai on 2024/7/17.
//

import UIKit
import Statsig
import Components

public struct OOGStatsigRemoteConfig<T: StatsigDynamicConfigValue> {
    private let name: String
    private let key: String
    private let defaultValue: T
    
    public init(
        name: String,
        key: String,
        defaultValue: T
    ) {
        self.name = name
        self.key = key
        self.defaultValue = defaultValue
    }
    
    public var config: T {
        return Statsig.getConfig(name).getValue(
            forKey: key,
            defaultValue: defaultValue
        )
    }
    
    public var value: T {
        if let res = Statsig.getConfig(name).value as? T {
            return res
        } else {
            return defaultValue
        }
    }
}

public protocol OOGStatsigExperiment: CaseIterable, RawRepresentable where RawValue == String {
    associatedtype Key: RawRepresentable<String>
}

public protocol OOGStatsigConfigProtocol {
    static var apiKey: String { get }
    static var env: StatsigEnvironment.EnvironmentTier { get }
    associatedtype Experiment: OOGStatsigExperiment
}

public extension OOGStatsigConfigProtocol {
    
    static func update(customConfig: (inout OOGStatsigCustomConfig) -> Void) {
        var cfg = OOGStatsigCustomConfig()
        customConfig(&cfg)
        let user = cfg.user
        Statsig.updateUser(user)
    }
    
    static func start(customConfig: (inout OOGStatsigCustomConfig) -> Void,
                      completion: ((_ sTableID: String?) -> Void)?) {
        StatsigHelper.start(
            sdkKey: apiKey,
            env: env,
            customConfig: customConfig,
            completion: completion
        )
    }
    
    static func waitForStart(_ block:(() -> Void)?) {
        StatsigHelper.waitForStart {
            DispatchQueue.main.async {
                block?()
            }
        }
    }
    
    static func experiment<T: StatsigDynamicConfigValue>(_ name: Experiment, key: Experiment.Key, default value: T) -> T {
        let exp = Statsig.getExperiment(name.rawValue)
        
        return exp.getValue(forKey: key.rawValue, defaultValue: value)
    }
    
    static func isUserIn(experiment: Experiment) -> Bool {
        let exp = Statsig.getExperiment(experiment.rawValue)
#if DEBUG
        if exp.isUserInExperiment ||  exp.ruleID.contains(":override") {
            return true
        }
        return false
#else
        return exp.isUserInExperiment
#endif
    }
    
    static func sendExperimentToMixpanel(name: Experiment, handler: (_ name: String, _ group: String) -> Void) {
        let exp = Statsig.getExperiment(name.rawValue)
        if exp.isUserInExperiment {
            handler(exp.name, exp.groupName ?? "")
        }
    }
}

public struct OOGStatsigCustomConfig {
    
    public var sub_ID: String?
    public var mxDistinctId: String = ""
    public var isSubscriber: Bool?
    
    public var total_completed_workouts: Int = 0
    public var total_liked_workouts: Int = 0
    public var is_notify_grant: Bool = false
    public var user_bmi: Float?
    
    public var dict: [String: Any]?
    
    public var first_seen: String?
    public var first_version: String?
    public var user_type: String?
    
    public var launchDay: Int?
    
    public var af_property: [String: StatsigUserCustomTypeConvertible] = [:]
    
    fileprivate var user: StatsigUser {
        guard let uid = sub_ID else {
            return .init()
        }
        var param: [String: StatsigUserCustomTypeConvertible] = [
            "mixpanel_distinct_id": mxDistinctId,
            "last_seen": Date().yearMonthDayString,
            "is_subscriber": isSubscriber ?? false,
            "total_completed_workouts": "\(total_completed_workouts)",
            "total_liked_workouts": "\(total_liked_workouts)",
            "is_notify_grant": is_notify_grant
        ]
        if let b = user_bmi {
            param["user_bmi"] = Double(b)
        }
        if let s = first_seen {
            param["first_seen"] = s
        }
        if let v = first_version {
            param["first_version"] = v
        }
        if let t = user_type {
            param["user_type"] = t
        }
        if let a = dict?["active_level"] as? String {
            param["active_level"] = a
        }
        if let a = dict?["special_program"] as? [String] {
            param["special_program"] = a
        }
        if let a = dict?["user_age"] as? Int {
            param["user_age"] = "\(a)"
        }
        if let a = dict?["user_age_group"] as? String {
            param["user_age_group"] = a
        }
        if let a = dict?["user_fitness_level"] as? String {
            param["user_fitness_level"] = a
        }
        if let a = dict?["user_focus_areas"] as? [String] {
            param["user_focus_areas"] = a
        }
        if let a = dict?["user_motivates"] as? String {
            param["user_motivates"] = a
        }
        if let a = dict?["user_source"] as? String {
            param["user_source"] = a
        }
        if let a = dict?["web_version"] as? String {
            param["web_version"] = a
        }
        if let a = launchDay {
            param["version_launch_day"] = Double(a)
        }
        if af_property.count > 0 {
            for (k, value) in af_property {
                guard let v = value as? StatsigUserCustomTypeConvertible else {
                    continue
                }
                param[k] = v
            }
        }
        return .init(userID: uid, custom: param)
    }
}

fileprivate class StatsigHelper {
    
    private static var started: Bool = false
    
    private static var queue: DispatchQueue = .init(label: "com.StatsigHelper.start")
        
    static func start(
        sdkKey: String,
        env: StatsigEnvironment.EnvironmentTier,
        customConfig: (inout OOGStatsigCustomConfig) -> Void,
        completion: ((_ sTableID: String?) -> Void)?
    ) {
        var cfg = OOGStatsigCustomConfig()
        customConfig(&cfg)
        let user = cfg.user
        let opt = StatsigOptions(environment: StatsigEnvironment(tier: env))
        
        queue.async {
            let sem = DispatchSemaphore(value: 0)
            Statsig.start(
                sdkKey: sdkKey,
                user: user,
                options: opt
            ) { errorMessage in
                Self.started = true
                completion?(Statsig.getStableID())
                sem.signal()
            }
            let dur = opt.initTimeout + 0.01
            sem.wait(timeout: .now() + dur)
        }
    }
    
    fileprivate static func waitForStart(block: @escaping () -> Void) {
        if started {
            block()
            return
        }
        queue.async(flags: .barrier, execute: block)
    }
    
}
