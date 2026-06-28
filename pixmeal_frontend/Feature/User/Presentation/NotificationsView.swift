import SwiftUI
import Combine

struct AppNotificationUI: Identifiable, Hashable {
    let id: UUID
    let title: String
    let message: String
    let iconName: String
    let scheduledTime: String
    var isEnabled: Bool
    var isRead: Bool
    var readAt: Date?
    
    init(
        id: UUID = UUID(),
        title: String,
        message: String,
        iconName: String,
        scheduledTime: String,
        isEnabled: Bool = true,
        isRead: Bool = false,
        readAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.iconName = iconName
        self.scheduledTime = scheduledTime
        self.isEnabled = isEnabled
        self.isRead = isRead
        self.readAt = readAt
    }
}

@MainActor
final class NotificationsViewModel: ObservableObject {
    
    @Published var notifications: [AppNotificationUI] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let service: NotificationAPIServiceProtocol
    
    init(service: NotificationAPIServiceProtocol = MockNotificationAPIService()) {
        self.service = service
    }
    
    func loadNotifications() async {
        isLoading = true
        errorMessage = nil
        
        do {
            notifications = try await service.getNotifications()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func toggleNotification(_ notification: AppNotificationUI) {
        guard let index = notifications.firstIndex(where: { $0.id == notification.id }) else {
            return
        }
        
        notifications[index].isEnabled.toggle()
        let updatedNotification = notifications[index]
        
        Task {
            do {
                let savedNotification = try await service.updateNotification(updatedNotification)
                
                if let savedIndex = notifications.firstIndex(where: { $0.id == savedNotification.id }) {
                    notifications[savedIndex] = savedNotification
                }
            } catch {
                errorMessage = error.localizedDescription
                
                if let rollbackIndex = notifications.firstIndex(where: { $0.id == notification.id }) {
                    notifications[rollbackIndex] = notification
                }
            }
        }
    }
}

struct NotificationsView: View {
    
    @StateObject private var viewModel = NotificationsViewModel()
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    
                    summaryCard
                    
                    if viewModel.isLoading {
                        loadingCard
                    } else {
                        remindersCard
                    }
                    
                    smartRemindersCard
                    
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .task {
            await viewModel.loadNotifications()
        }
        .alert("Something went wrong", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { _ in viewModel.errorMessage = nil }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Unknown error")
        }
    }
    
    private var header: some View {
        HStack(spacing: 14) {
            BackCircleButton()
            
            Text("Notifications")
                .font(.pixMeal(.bold, size: 30))
                .foregroundColor(.pixTextDark)
            
            Spacer()
        }
        .padding(.top, 38)
    }
    
    private var summaryCard: some View {
        let enabledCount = viewModel.notifications.filter { $0.isEnabled }.count
        
        return HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.pixButtonGreen.opacity(0.7))
                    .frame(width: 58, height: 58)
                
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.pixTextDark)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text("\(enabledCount) reminders active")
                    .font(.pixMeal(.bold, size: 18))
                    .foregroundColor(.pixTextDark)
                
                Text("Manage your meal and progress reminders.")
                    .font(.pixMeal(.medium, size: 13))
                    .foregroundColor(.pixTextLight)
                    .lineSpacing(3)
            }
            
            Spacer()
        }
        .padding(18)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
    
    private var loadingCard: some View {
        NotificationSectionCard(title: "Reminders") {
            HStack(spacing: 12) {
                ProgressView()
                
                Text("Loading reminders...")
                    .font(.pixMeal(.medium, size: 14))
                    .foregroundColor(.pixTextLight)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 20)
        }
    }
    
    private var remindersCard: some View {
        NotificationSectionCard(title: "Reminders") {
            VStack(spacing: 14) {
                ForEach(viewModel.notifications) { notification in
                    NotificationRow(
                        notification: notification,
                        onToggle: {
                            viewModel.toggleNotification(notification)
                        }
                    )
                }
            }
        }
    }
    
    private var smartRemindersCard: some View {
        NotificationSectionCard(title: "Smart reminders") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Later, PixMeal can generate reminders based on your habits, goals, and missing meals.")
                    .font(.pixMeal(.medium, size: 13))
                    .foregroundColor(.pixTextLight)
                    .lineSpacing(4)
                
                Text("Example: “You are close to your protein target.”")
                    .font(.pixMeal(.semiBold, size: 13))
                    .foregroundColor(.pixTextDark)
            }
        }
    }
}

struct NotificationSectionCard<Content: View>: View {
    
    let title: String
    let content: () -> Content
    
    init(
        title: String,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.pixMeal(.bold, size: 24))
                .foregroundColor(.pixTextDark)
            
            Rectangle()
                .fill(Color.pixTextLight.opacity(0.35))
                .frame(height: 1)
            
            content()
        }
        .padding(20)
        .background(Color.white.opacity(0.62))
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
}

struct NotificationRow: View {
    
    let notification: AppNotificationUI
    let onToggle: () -> Void
    
    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            iconView
            
            VStack(alignment: .leading, spacing: 5) {
                Text(notification.title)
                    .font(.pixMeal(.semiBold, size: 15))
                    .foregroundColor(.pixTextDark)
                    .lineLimit(1)
                
                Text(notification.message)
                    .font(.pixMeal(.medium, size: 12))
                    .foregroundColor(.pixTextLight)
                    .lineSpacing(3)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(notification.scheduledTime)
                    .font(.pixMeal(.semiBold, size: 11))
                    .foregroundColor(.pixTextDark.opacity(0.65))
            }
            
            Toggle(
                "",
                isOn: Binding(
                    get: { notification.isEnabled },
                    set: { _ in onToggle() }
                )
            )
            .labelsHidden()
            .scaleEffect(0.78)
            .frame(width: 48)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(notification.isEnabled ? 0.9 : 0.55))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
    
    private var iconView: some View {
        ZStack {
            Circle()
                .fill(notification.isEnabled ? Color.pixButtonGreen.opacity(0.45) : Color.white.opacity(0.7))
                .frame(width: 46, height: 46)
            
            Image(systemName: notification.iconName)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.pixTextDark)
        }
    }
}

#Preview {
    NotificationsView()
        .environmentObject(AppStateViewModel())
        .environmentObject(OnboardingViewModel())
        .environmentObject(DashboardViewModel())
}
