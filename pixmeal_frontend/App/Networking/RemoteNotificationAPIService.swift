import Foundation

final class RemoteNotificationAPIService: NotificationAPIServiceProtocol {
    
    private let client: APIClient
    private let tokenProvider: () -> String?
    
    init(
        client: APIClient = .shared,
        tokenProvider: @escaping () -> String? = { nil }
    ) {
        self.client = client
        self.tokenProvider = tokenProvider
    }
    
    func getNotifications() async throws -> [AppNotificationUI] {
        let response: [NotificationResponseDTO] = try await client.get(
            path: "/notifications",
            token: tokenProvider()
        )
        
        return response.map { $0.toUI() }
    }
    
    func updateNotification(_ notification: AppNotificationUI) async throws -> AppNotificationUI {
        let request = UpdateNotificationRequestDTO(
            isEnabled: notification.isEnabled,
            isRead: notification.isRead
        )
        
        let response: NotificationResponseDTO = try await client.put(
            path: "/notifications/\(notification.id.uuidString)",
            body: request,
            token: tokenProvider()
        )
        
        return response.toUI()
    }
}

private struct NotificationResponseDTO: Decodable {
    let id: UUID
    let title: String
    let message: String
    let iconName: String
    let scheduledTime: String
    let isEnabled: Bool
    let isRead: Bool
    let readAt: Date?
    
    func toUI() -> AppNotificationUI {
        AppNotificationUI(
            id: id,
            title: title,
            message: message,
            iconName: iconName,
            scheduledTime: scheduledTime,
            isEnabled: isEnabled,
            isRead: isRead,
            readAt: readAt
        )
    }
}

private struct UpdateNotificationRequestDTO: Encodable {
    let isEnabled: Bool
    let isRead: Bool
}
