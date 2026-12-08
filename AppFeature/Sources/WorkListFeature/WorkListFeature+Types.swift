import AppCore
import CharacterCardListFeature
import ComposableArchitecture
import Foundation
import StoryListFeature
import WorkDetailFeature

public extension WorkListFeature {
    /// サイドバーで選択されている項目。
    enum SidebarSelection: Hashable {
        case allWorks
        case work(Work.ID)
    }

    /// 作品を選択しているときに右側へ表示する内容。
    enum WorkContentSelection: Hashable {
        case general
        case characters
        case story
    }

    @ObservableState
    struct State: Equatable {
        public var works: [Work] = []
        public var isLoading = false
        public var isShowingCreateModal = false
        public var createModalForm = CreateModalFormState()
        public var errorMessage: String?
        public var selectedSidebarItem: SidebarSelection = .allWorks
        public var selectedWorkContent: WorkContentSelection = .general
        public var detail: WorkDetailFeature.State?
        public var characterCardList: CharacterCardListFeature.State?
        public var storyList: StoryListFeature.State?

        public init() {}
    }

    /// 作品作成モーダルの入力内容。
    struct CreateModalFormState: Equatable {
        public var title: String = ""
        public var summary: String = ""
        public var styleMemo: String = ""
        public var theme: String = ""

        public init() {}
    }

    /// Client 由来の失敗をユーザー向けメッセージとして持ち回すための型。
    struct FailureReason: Error, Equatable, Sendable {
        public let message: String

        public init(_ message: String) {
            self.message = message
        }
    }
}
