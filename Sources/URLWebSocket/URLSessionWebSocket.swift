// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
#if canImport(CombineX)
import CombineX
#else
import Combine
#endif

open class URLSessionWebSocket: NSObject, @unchecked Sendable {
    
    open var session: URLSession!
    
    /// 请求task，保持长连接的task
    var task: URLSessionWebSocketTask?
    
    /// url地址
    open var url: URL? {
        didSet {
            if let url {
                if url != request?.url {
                    request = URLRequest(url: url)
                }
            } else {
                request = nil
            }
        }
    }
    
    /// 请求对象
    open var request: URLRequest? {
        didSet {
            if let request {
                if url != request.url {
                    url = request.url
                }
            } else {
                url = nil
            }
        }
    }
    
    open var subscriptionSet = Set<AnyCancellable>()
    
    /// 消息body最大大小
    open var maxMessageSize = 10240
    
    /// 代理
    open var willOpenPublisher = PassthroughSubject<Void, Never>()
    open var onOpenPublisher = PassthroughSubject<Void, Never>()
    open var onPongPublisher = PassthroughSubject<Void, Never>()
    open var onDataPublisher = PassthroughSubject<Data, Never>()
    open var onErrorPublisher = PassthroughSubject<Error, Never>()
    open var onClosePublisher = PassthroughSubject<(Int, String?), Never>()
    
    let delegateQueue = OperationQueue()
    
    /// 连接状态
    public var state: WebSocketState {
        guard let task else {
            return WebSocketState.closed
        }
        switch task.state {
        case .running:
            return WebSocketState.connected
        case .suspended:
            return WebSocketState.suspended
        case .canceling:
            return WebSocketState.closing
        case .completed:
            return WebSocketState.closed
        @unknown default:
            return WebSocketState.closed
        }
    }
    
    /// 自动重连接
    public var isAutoReconnect = true
    
    /// 重连间隔
    public var retryDuration: UInt32 = 1
    
    public init(request: URLRequest? = nil) {
        self.request = request
        super.init()
        setup()
    }
    
    public func setup() {
        session = URLSession(configuration: .default, delegate: self, delegateQueue: delegateQueue)
    }
    
    /// 开始连接
    public func open() {
        if state == .connected || state == .connecting {
            logInfo("state为connected，不需要连接")
            return
        }
        self.willOpenPublisher.send()
        guard let request else {
            logError("准备开始连接ws时，没有url request，无法连接")
            return
        }

        task = session.webSocketTask(with: request)
        task?.maximumMessageSize = maxMessageSize
        logInfo("开始连接\(request.url?.absoluteString ?? "")")
        task?.resume()
    }
    
    /// 延迟1s后重连
    func reConnectDelay() {
        guard isAutoReconnect else {
            logInfo("ws中断了，不需要重新连接")
            return
        }
        logInfo("尝试重新连接")
        if state == .connected {
            logInfo("当前状态是连接中，不用重连")
            return
        }
        Task {
            sleep(retryDuration)
            self.open()
        }
    }
}
