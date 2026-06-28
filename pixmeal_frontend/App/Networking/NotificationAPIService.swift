import Foundation

protocol NotificationAPIServiceProtocol {
    func getNotifications() async throws -> [AppNotificationUI]
    func updateNotification(_ notification: AppNotificationUI) async throws -> AppNotificationUI
}

final class MockNotificationAPIService: NotificationAPIServiceProtocol {
    
    private var notifications: [AppNotificationUI] = [
        AppNotificationUI(
            title: "Breakfast check-in",
            message: "Start your day by logging your first meal.",
            iconName: "sunrise.fill",
            scheduledTime: "08:30"
        ),
        AppNotificationUI(
            title: "Protein reminder",
            message: "You may need more protein to reach your goal today.",
            iconName: "bolt.heart.fill",
            scheduledTime: "14:00"
        ),
        AppNotificationUI(
            title: "Dinner reminder",
            message: "Don’t forget to log your dinner.",
            iconName: "moon.stars.fill",
            scheduledTime: "20:00"
        ),
        AppNotificationUI(
            title: "Weekly progress",
            message: "Review your calories, macros, and badges for the week.",
            iconName: "chart.bar.fill",
            scheduledTime: "Sunday"
        )
    ]
    
    func getNotifications() async throws -> [AppNotificationUI] {
        try await simulateDelay()
        return notifications
    }
    
    func updateNotification(_ notification: AppNotificationUI) async throws -> AppNotificationUI {
        try await simulateDelay()
        
        guard let index = notifications.firstIndex(where: { $0.id == notification.id }) else {
            throw APIError.notFound
        }
        
        notifications[index] = notification
        return notification
    }
    
    private func simulateDelay() async throws {
        try await Task.sleep(nanoseconds: 250_000_000)
    }
}
