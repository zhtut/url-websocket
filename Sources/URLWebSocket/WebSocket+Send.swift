//
//  WebSocket+Send.swift
//  combine-websocket
//
//  Created by tutuzhou on 2025/10/12.
//
import Foundation
import LoggingKit
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

// MARK: send
extension URLSessionWebSocket {
    
    /// 关闭连接
    /// - Parameters:
    ///   - closeCode: 关闭的code，可不填
    ///   - reason: 关闭的原因，可不填
    public func close(_ closeCode: URLSessionWebSocketTask.CloseCode = .normalClosure,
                      reason: String? = nil) async throws {
        if state == .connected {
            task?.cancel(with: closeCode, reason: reason?.data(using: .utf8))
        }
    }
    
    /// 发送字符串
    /// - Parameter string: 要发送的字符串
    public func send(_ string: String) async throws {
        guard state == .connected else {
            logError("连接没有成功，发送失败")
            return
        }
        logInfo("发送string:\(string)")
        try await task?.send(.string(string))
    }
    
    /// 发送data
    /// - Parameter data: 要发送的data
    public func send(_ data: Data) async throws {
        guard state == .connected else {
            logError("连接没有成功，发送失败")
            return
        }
        logInfo("发送Data:\(data.count)")
        try await task?.send(.data(data))
    }
    
    /// 发送一个ping
    public func sendPing() async throws {
        return try await withCheckedThrowingContinuation { continuation in
            task?.sendPing(pongReceiveHandler: { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            })
        }
    }
}
