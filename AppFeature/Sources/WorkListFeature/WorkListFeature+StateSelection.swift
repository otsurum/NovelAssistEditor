import AppCore
import CharacterCardListFeature
import StoryListFeature
import WorkDetailFeature

extension WorkListFeature.State {
    /// サイドバーで選択中の作品。未選択、または一覧に存在しない場合は `nil`。
    var selectedWork: Work? {
        guard case let .work(id) = selectedSidebarItem else { return nil }
        return works.first(where: { $0.id == id })
    }

    /// 作品一覧の該当要素を差し替える。該当が無ければ何もしない。
    mutating func updateWorkInList(_ updatedWork: Work) {
        guard let index = works.firstIndex(where: { $0.id == updatedWork.id }) else { return }
        works[index] = updatedWork
    }

    /// 指定した作品を選択する。一覧に無い作品でも選択できる。
    mutating func select(_ work: Work) {
        selectedSidebarItem = .work(work.id)
        selectedWorkContent = .general
        attachChildren(for: work)
    }

    /// サイドバーの選択変更を反映する。存在しない作品が指定された場合は選択を解除する。
    mutating func select(_ selection: WorkListFeature.SidebarSelection) {
        guard
            case let .work(id) = selection,
            let work = works.first(where: { $0.id == id })
        else {
            clearSelection()
            return
        }

        select(work)
    }

    /// 作品一覧の再取得後に、選択状態と子 Feature を現在の一覧へ合わせる。
    /// 選択中の作品を編集中の場合は、入力内容を失わないよう子 Feature を作り直さない。
    mutating func reconcileSelection() {
        guard let selectedWork else {
            clearSelection()
            return
        }

        guard detail?.isEditing != true || detail?.work.id != selectedWork.id else { return }

        attachChildren(for: selectedWork)
    }

    /// 更新後の作品を一覧へ反映し、選択中であれば子 Feature も作り直す。
    mutating func applyUpdatedWork(_ updatedWork: Work) {
        updateWorkInList(updatedWork)

        guard selectedSidebarItem == .work(updatedWork.id) else { return }

        attachChildren(for: updatedWork)
    }

    /// 作品の選択を解除し、「すべての作品」表示へ戻す。
    mutating func clearSelection() {
        selectedSidebarItem = .allWorks
        selectedWorkContent = .general
        detail = nil
        characterCardList = nil
        storyList = nil
    }

    /// 選択中の作品に対応する子 Feature の State を作り直す。
    mutating func attachChildren(for work: Work) {
        detail = WorkDetailFeature.State(work: work)
        characterCardList = CharacterCardListFeature.State(characters: work.characters)
        storyList = StoryListFeature.State(work: work)
    }
}
