import SwiftUI

struct DashBoardView: View {
    
    @EnvironmentObject private var dashboardVM: DashboardViewModel
    
    var onMealsTapped: () -> Void
    var onAddMealTapped: () -> Void
    var onProfileTapped: () -> Void
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    header
                    
                    Dashboardcard(cardHeight: 220) {
                        DailyCaloriesCard(dashboardVM: dashboardVM)
                    }
                    
                    HStack(spacing: 16) {
                        Button {
                            onMealsTapped()
                        } label: {
                            Dashboardcard(cardTitle: "Your meals") {
                                VStack(alignment: .leading, spacing: 8) {
                                    if dashboardVM.mealsForSelectedDate.isEmpty {
                                        Text("No meals yet")
                                            .font(.pixMeal(.medium, size: 12))
                                            .foregroundColor(.pixTextLight)
                                            .padding(.top, 8)
                                    } else {
                                        ForEach(Array(dashboardVM.mealsForSelectedDate.prefix(2))) { meal in
                                            HStack {
                                                Text(meal.name)
                                                    .font(.pixMeal(.medium, size: 12))
                                                    .foregroundColor(.pixTextDark)
                                                    .lineLimit(1)
                                                
                                                Spacer()
                                                
                                                Text("\(Int(meal.calories))")
                                                    .font(.pixMeal(.semiBold, size: 12))
                                                    .foregroundColor(.pixTextLight)
                                            }
                                        }
                                    }
                                }
                                .padding(.top, 4)
                            }
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            onAddMealTapped()
                        } label: {
                            Dashboardcard(
                                cardColor: .pixCardDark,
                                cardTitle: "Add meal"
                            ) {
                                ZStack {
                                    Image(systemName: "plus")
                                        .font(.system(size: 48, weight: .semibold))
                                        .foregroundColor(.pixTextDark)
                                }
                                .frame(maxWidth: .infinity, maxHeight: 100)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Dashboardcard(cardHeight: 178, cardTitle: "Weekly stats") {
                        WeeklyStatsCard(dashboardVM: dashboardVM)
                    }
                    
                    Dashboardcard(cardHeight: 178, cardTitle: "Badges") {
                        BadgesCard(dashboardVM: dashboardVM)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(DateFormatter.dashboardDay.string(from: dashboardVM.selectedDate))
                    .font(.pixMeal(.bold, size: 40))
                    .foregroundColor(.pixTextDark)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Button {
                    onProfileTapped()
                } label: {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(Color.pixTextDark.opacity(0.75))
                }
                .buttonStyle(.plain)
            }
            
            HStack(spacing: 12) {
                Button {
                    dashboardVM.goToPreviousDay()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.pixTextDark)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.8))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                
                Text(DateFormatter.dashboardFullDate.string(from: dashboardVM.selectedDate))
                    .font(.pixMeal(.medium, size: 14))
                    .foregroundColor(.pixTextLight)
                
                Button {
                    dashboardVM.goToNextDay()
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.pixTextDark)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.8))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button {
                    dashboardVM.goToToday()
                } label: {
                    Text("Today")
                        .font(.pixMeal(.semiBold, size: 12))
                        .foregroundColor(.pixTextDark)
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(Color.pixButtonGreen)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 38)
        .padding(.bottom, 6)
    }
}

private extension DateFormatter {
    static let dashboardDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }()
    
    static let dashboardFullDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter
    }()
    
    static let weekdayLetter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter
    }()
}

struct DailyCaloriesCard: View {
    
    let dashboardVM: DashboardViewModel
    
    private var calorieProgress: Double {
        let goal = dashboardVM.dailyGoal.totalCalories
        
        guard goal > 0 else {
            return 0
        }
        
        return min(dashboardVM.consumedCalories / goal, 1)
    }
    
    var body: some View {
        HStack(spacing: 18) {
            MacroProgressRing(
                progress: calorieProgress,
                centerText: "KCAL:\n\(Int(dashboardVM.consumedCalories))/\(Int(dashboardVM.dailyGoal.totalCalories))",
                subtitle: "Calorie\ntrack"
            )
            .frame(width: 120, height: 120)
            
            VStack(alignment: .leading, spacing: 12) {
                MacroLine(
                    title: "Carb",
                    value: dashboardVM.consumedCarbs,
                    target: dashboardVM.dailyGoal.carbs
                )
                
                MacroLine(
                    title: "Protein",
                    value: dashboardVM.consumedProtein,
                    target: dashboardVM.dailyGoal.protein
                )
                
                MacroLine(
                    title: "Fat",
                    value: dashboardVM.consumedFat,
                    target: dashboardVM.dailyGoal.fat
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

struct MacroProgressRing: View {
    
    let progress: Double
    let centerText: String
    let subtitle: String
    
    private var safeProgress: Double {
        min(max(progress, 0), 1)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.pixTextLight.opacity(0.18), lineWidth: 12)
            
            Circle()
                .trim(from: 0, to: safeProgress)
                .stroke(Color.pixButtonGreen, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 4) {
                Text(centerText)
                    .font(.pixMeal(.bold, size: 12))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.pixTextDark)
                
                Text(subtitle)
                    .font(.pixMeal(.medium, size: 10))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.pixTextLight)
            }
        }
    }
}

struct MacroLine: View {
    
    let title: String
    let value: Double
    let target: Double
    
    private var progress: Double {
        guard target > 0 else {
            return 0
        }
        
        return min(value / target, 1)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(.pixMeal(.semiBold, size: 12))
                    .foregroundColor(.pixTextDark)
                
                Spacer()
                
                Text("\(Int(value))/\(Int(target))g")
                    .font(.pixMeal(.medium, size: 11))
                    .foregroundColor(.pixTextLight)
            }
            
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.pixTextLight.opacity(0.15))
                    
                    Capsule()
                        .fill(Color.pixButtonGreen)
                        .frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 7)
        }
    }
}

struct WeeklyStatsCard: View {
    
    let dashboardVM: DashboardViewModel
    
    private let maxBarHeight: CGFloat = 90
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            statBar(at: 0)
            statBar(at: 1)
            statBar(at: 2)
            statBar(at: 3)
            statBar(at: 4)
            statBar(at: 5)
            statBar(at: 6)
        }
        .padding(.top, 8)
    }
    
    @ViewBuilder
    private func statBar(at index: Int) -> some View {
        if index < dashboardVM.weeklyCalorieStats.count {
            WeeklyStatBarView(
                caloriesText: caloriesText(for: index),
                progress: progress(for: index),
                date: dateForIndex(index),
                selectedDate: dashboardVM.selectedDate,
                maxBarHeight: maxBarHeight
            )
        } else {
            WeeklyStatBarView(
                caloriesText: "0",
                progress: 0,
                date: dateForIndex(index),
                selectedDate: dashboardVM.selectedDate,
                maxBarHeight: maxBarHeight
            )
            .opacity(0.35)
        }
    }
    
    private func progress(for index: Int) -> Double {
        guard index < dashboardVM.weeklyCalorieStats.count else {
            return 0
        }
        
        return dashboardVM.weeklyCalorieStats[index].progress
    }
    
    private func caloriesText(for index: Int) -> String {
        let estimatedCalories = dashboardVM.dailyGoal.totalCalories * progress(for: index)
        return "\(Int(estimatedCalories))"
    }
    
    private func dateForIndex(_ index: Int) -> Date {
        Calendar.current.date(
            byAdding: .day,
            value: index - 6,
            to: dashboardVM.selectedDate
        ) ?? dashboardVM.selectedDate
    }
}

struct WeeklyStatBarView: View {
    
    let caloriesText: String
    let progress: Double
    let date: Date
    let selectedDate: Date
    let maxBarHeight: CGFloat
    
    private var safeProgress: Double {
        min(max(progress, 0), 1)
    }
    
    private var isSelectedDay: Bool {
        Calendar.current.isDate(
            date,
            inSameDayAs: selectedDate
        )
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(caloriesText)
                .font(.pixMeal(.medium, size: 9))
                .foregroundColor(.pixTextLight)
            
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.pixButtonGreen.opacity(isSelectedDay ? 1 : 0.45))
                .frame(
                    width: 24,
                    height: max(8, maxBarHeight * CGFloat(safeProgress))
                )
            
            Text(DateFormatter.weekdayLetter.string(from: date))
                .font(.pixMeal(.semiBold, size: 11))
                .foregroundColor(isSelectedDay ? .pixTextDark : .pixTextLight)
        }
        .frame(maxWidth: .infinity)
    }
}

struct BadgesCard: View {
    
    let dashboardVM: DashboardViewModel
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(dashboardVM.achievements) { badge in
                    AchievementBadgeView(badge: badge)
                }
            }
            .padding(.top, 12)
        }
    }
}

struct AchievementBadgeView: View {
    
    let badge: Achievement
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(badge.isUnlocked ? 0.9 : 0.45))
                    .frame(width: 58, height: 58)
                
                Image(systemName: badge.isUnlocked ? badge.iconName : "lock.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(
                        badge.isUnlocked
                        ? Color.pixTextDark
                        : Color.pixTextLight.opacity(0.65)
                    )
            }
            
            Text(badge.title)
                .font(.pixMeal(.semiBold, size: 11))
                .foregroundColor(badge.isUnlocked ? .pixTextDark : .pixTextLight)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 78)
        }
        .opacity(badge.isUnlocked ? 1 : 0.55)
    }
}
