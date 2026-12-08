import AppCore
import CharacterCardListFeature
import ComposableArchitecture
import Foundation
import StoryListFeature
import WorkDetailFeature

/// 作品一覧と、選択中の作品に紐づく詳細・登場人物・ストーリーを束ねる Feature。
///
/// State / Action の定義は `WorkListFeature+Types.swift` と `WorkListFeature+Action.swift`、
/// 選択状態の更新ロジックは `WorkListFeature+StateSelection.swift` にある。
@Reducer
public struct WorkListFeature {
    @Dependency(\.workListClient) var workListClient

    /// 章本文の自動保存を、作品と章の組ごとにキャンセル可能にするための識別子。
    private struct ChapterBodySaveID: Hashable {
        let workID: Work.ID
        let chapterID: Chapter.ID
    }

    public init() {}

    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.isLoading = true
                return .run { [workListClient] send in
                    do {
                        let works = try await workListClient.fetchWorks()
                        await send(.worksResponse(.success(works)))
                    } catch {
                        await send(
                            .worksResponse(
                                .failure(FailureReason(error.localizedDescription))
                            )
                        )
                    }
                }

            case .showCreateModal:
                state.isShowingCreateModal = true
                return .none

            case .hideCreateModal:
                state.isShowingCreateModal = false
                state.createModalForm = CreateModalFormState()
                return .none

            case let .worksResponse(.success(works)):
                state.isLoading = false
                state.works = works
                state.errorMessage = nil
                state.reconcileSelection()
                return .none

            case let .worksResponse(.failure(reason)):
                state.isLoading = false
                state.errorMessage = reason.message
                return .none

            case let .detail(.updateWorkResponse(.success(updatedWork))):
                state.updateWorkInList(updatedWork)
                state.characterCardList?.characters = updatedWork.characters
                state.storyList?.work = updatedWork
                return .none

            case .detail:
                return .none

            case let .workTapped(work):
                state.select(work)
                return .none

            case let .sidebarSelectionChanged(selection):
                state.select(selection ?? .allWorks)
                return .none

            case let .workContentSelectionChanged(selection):
                state.selectedWorkContent = selection ?? .general
                return .none

            case let .characterCardList(.delegate(.characterCreated(character))):
                guard var updatedWork = state.selectedWork else { return .none }

                updatedWork.characters.append(character)
                updatedWork.updatedAt = .now
                state.errorMessage = nil

                return save(updatedWork, response: { .createCharacterResponse($0) })

            case .characterCardList:
                return .none

            case let .storyList(.delegate(.chapterCreated(chapter))):
                guard var updatedWork = state.selectedWork else { return .none }

                updatedWork.story.chapters.append(chapter)
                updatedWork.updatedAt = .now
                state.errorMessage = nil

                return save(updatedWork, response: { .createChapterResponse($0) })

            case let .storyList(.delegate(.chapterBodySaveRequested(chapter))):
                guard
                    var updatedWork = state.selectedWork,
                    let chapterIndex = updatedWork.story.chapters.firstIndex(where: { $0.id == chapter.id })
                else {
                    return .none
                }

                updatedWork.story.chapters[chapterIndex] = chapter
                updatedWork.updatedAt = .now
                let workToSave = updatedWork
                let saveID = ChapterBodySaveID(workID: workToSave.id, chapterID: chapter.id)

                state.updateWorkInList(workToSave)
                state.storyList?.work = workToSave
                if state.detail?.isEditing != true {
                    state.detail = WorkDetailFeature.State(work: workToSave)
                }
                state.errorMessage = nil

                return save(workToSave, response: { .updateChapterBodyResponse($0) })
                    .cancellable(id: saveID, cancelInFlight: true)

            case .storyList:
                return .none

            case let .createCharacterResponse(.success(updatedWork)):
                state.applyUpdatedWork(updatedWork)
                state.selectedWorkContent = .characters
                state.errorMessage = nil
                return .none

            case let .createChapterResponse(.success(updatedWork)):
                state.applyUpdatedWork(updatedWork)
                state.selectedWorkContent = .story
                state.errorMessage = nil
                return .none

            case let .updateChapterBodyResponse(.success(updatedWork)):
                // 保存要求より後に編集が進んでいる場合は、エディタの内容を巻き戻さない。
                if
                    let editingChapter = state.storyList?.textEditor?.chapter,
                    let savedChapter = updatedWork.story.chapters.first(where: { $0.id == editingChapter.id }),
                    savedChapter.body != editingChapter.body
                {
                    return .none
                }

                state.updateWorkInList(updatedWork)
                if state.selectedSidebarItem == .work(updatedWork.id) {
                    state.storyList?.work = updatedWork
                    state.characterCardList?.characters = updatedWork.characters
                    if state.detail?.isEditing != true {
                        state.detail = WorkDetailFeature.State(work: updatedWork)
                    }
                }
                state.errorMessage = nil
                return .none

            case let .createCharacterResponse(.failure(reason)),
                 let .createChapterResponse(.failure(reason)),
                 let .updateChapterBodyResponse(.failure(reason)):
                state.errorMessage = reason.message
                return .none

            case .createWork:
                let work = Work(
                    title: state.createModalForm.title,
                    summary: state.createModalForm.summary.isEmpty ? nil : state.createModalForm.summary,
                    styleMemo: state.createModalForm.styleMemo.isEmpty ? nil : state.createModalForm.styleMemo,
                    theme: state.createModalForm.theme.isEmpty ? nil : state.createModalForm.theme
                )
                state.isShowingCreateModal = false
                state.createModalForm = CreateModalFormState()
                state.errorMessage = nil

                return .run { [workListClient] send in
                    do {
                        try await workListClient.create(work)
                        let works = try await workListClient.fetchWorks()
                        await send(.worksResponse(.success(works)))
                    } catch {
                        await send(.createWorkFailed(message: error.localizedDescription))
                    }
                }

            case let .updateFormTitle(title):
                state.createModalForm.title = title
                return .none

            case let .updateFormSummary(summary):
                state.createModalForm.summary = summary
                return .none

            case let .updateFormStyleMemo(styleMemo):
                state.createModalForm.styleMemo = styleMemo
                return .none

            case let .updateFormTheme(theme):
                state.createModalForm.theme = theme
                return .none

            case let .createWorkFailed(errorMessage):
                state.errorMessage = errorMessage
                return .none
            }
        }
        .ifLet(\.detail, action: \.detail) {
            WorkDetailFeature()
        }
        .ifLet(\.characterCardList, action: \.characterCardList) {
            CharacterCardListFeature()
        }
        .ifLet(\.storyList, action: \.storyList) {
            StoryListFeature()
        }
    }

    /// 作品を永続化し、結果を `response` で組み立てた Action として返す。
    private func save(
        _ work: Work,
        response: @escaping @Sendable (Result<Work, FailureReason>) -> Action
    ) -> Effect<Action> {
        .run { [workListClient] send in
            do {
                try await workListClient.update(work)
                await send(response(.success(work)))
            } catch {
                await send(response(.failure(FailureReason(error.localizedDescription))))
            }
        }
    }
}
