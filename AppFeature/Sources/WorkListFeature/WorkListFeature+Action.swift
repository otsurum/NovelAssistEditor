import AppCore
import CharacterCardListFeature
import ComposableArchitecture
import StoryListFeature
import WorkDetailFeature

public extension WorkListFeature {
    @CasePathable
    enum Action: Equatable {
        case onAppear
        case detail(WorkDetailFeature.Action)
        case characterCardList(CharacterCardListFeature.Action)
        case storyList(StoryListFeature.Action)
        case showCreateModal
        case hideCreateModal
        case createWork
        case createWorkFailed(message: String)
        case createCharacterResponse(Result<Work, FailureReason>)
        case createChapterResponse(Result<Work, FailureReason>)
        case updateChapterBodyResponse(Result<Work, FailureReason>)
        case workTapped(Work)
        case sidebarSelectionChanged(SidebarSelection?)
        case workContentSelectionChanged(WorkContentSelection?)
        case worksResponse(Result<[Work], FailureReason>)
        case updateFormTitle(String)
        case updateFormSummary(String)
        case updateFormStyleMemo(String)
        case updateFormTheme(String)
    }
}
