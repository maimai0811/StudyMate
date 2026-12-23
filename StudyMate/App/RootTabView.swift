import SwiftData
import SwiftUI

struct RootTabView: View {
    @State private var selectedTab: AppTab = .today

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(AppTab.allCases) { tab in
                screen(for: tab)
                    .tabItem { Label(tab.title, systemImage: tab.systemImage) }
                    .tag(tab)
            }
        }
    }

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        switch tab {
        case .today: TodayView()
        case .schedule: ScheduleView()
        case .assignments: AssignmentsView()
        case .focus: FocusView()
        case .statistics: StatisticsView()
        }
    }
}

#Preview {
    RootTabView()
        .modelContainer(PreviewData.container)
}
