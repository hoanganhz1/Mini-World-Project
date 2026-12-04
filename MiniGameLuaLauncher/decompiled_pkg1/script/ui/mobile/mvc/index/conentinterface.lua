function MiniContentFriendsList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MiniContent"):UpdateFriendsList(tableView, idx)
end

function MiniContentFriendsList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MiniContent"):CellCount(tableView, idx)
end

function MiniContentFriendsList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MiniContent"):CellSize(tableView, idx)
end

function MiniContentFriendsList_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MiniContent"):CellWillRecycle(tableView, cell)
end

function MiniContentBottomFriendsList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MiniContent"):UpdateBottomFriendsList(tableView, idx)
end

function MiniContentBottomFriendsList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MiniContent"):BottomCellCount(tableView, idx)
end

function MiniContentBottomFriendsList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MiniContent"):BottomCellSize(tableView, idx)
end

function MiniContentBottomFriendsList_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MiniContent"):BottomCellWillRecycle(tableView, cell)
end

function MapRecommendModelList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateModelList(tableView, idx)
end

function MapRecommendModelList_numberOfCellsInTableView(tableView)
  print("MapRecommendModelList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ModelCellCount(tableView, idx)
end

function MapRecommendModelList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ModelCellSize(tableView, idx)
end

function MapRecommendModelList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreList(tableView, idx)
end

function MapRecommendMoreFrameMoreList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreList_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame1List_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1List_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame1List_numberOfCellsInTableView(tableView)
  print("MapRecommendModelListModelFrame1List_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame1List_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1List_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame1List_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1List_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame2List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame2List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame2List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame2List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame3List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame3List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame3List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame3List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame4List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame4List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame4List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame4List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame5List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame5List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame5List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame5List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame6List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame6List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame6List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame6List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame7List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame7List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame7List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame7List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame8List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame8List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame8List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame8List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame9List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame9List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame9List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame9List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame10List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame10List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame10List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame10List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame11List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateInternalList(tableView, idx)
end

function MapRecommendModelListModelFrame11List_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame11List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendModelListModelFrame11List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame1List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame1List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame1List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame1List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame2List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame2List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame2List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame2List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame3List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame3List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame3List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame3List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame4List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame4List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame4List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame4List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame5List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame5List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame5List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame5List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame6List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame6List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame6List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame6List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame7List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame7List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame7List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame7List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame8List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame8List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame8List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame8List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame9List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame9List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame9List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame9List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame10List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame10List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame10List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame10List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendMoreFrameMoreListModelFrame11List_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateMoreInternalList(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame11List_numberOfCellsInTableView(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):MoreInternalCellCount(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame11List_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):InternalCellSize(tableView, idx)
end

function MapRecommendMoreFrameMoreListModelFrame11List_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelList_tableCellTouched(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):TableCellTouched(tableView, cell)
end

function MapRecommendModelList_tableCellHighlight(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):TableCellHighlight(tableView, cell)
end

function MapRecommendModelList_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):TcrollViewDidScroll(tableView, cell)
end

function MapRecommendModelListModelFrame1List_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ScrollViewDidScroll(tableView, cell)
end

function MapRecommendModelListModelFrame2List_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ScrollViewDidScroll(tableView, cell)
end

function MapRecommendModelListModelFrame3List_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ScrollViewDidScroll(tableView, cell)
end

function MapRecommendModelListModelFrame4List_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ScrollViewDidScroll(tableView, cell)
end

function MapRecommendModelListModelFrame5List_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ScrollViewDidScroll(tableView, cell)
end

function MapRecommendModelListModelFrame6List_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ScrollViewDidScroll(tableView, cell)
end

function MapRecommendModelListModelFrame7List_scrollViewDidScroll(tableView, cell)
  return GetInst("UIManager"):GetCtrl("MapRecommend"):ScrollViewDidScroll(tableView, cell)
end

function MiniContent_CreateCreationMode()
  HasArchive = HasArchiveInList(4)
  if HasArchive then
    MiniLobbyFrameCenterLocalMap_OnClick()
  else
    GetInst("UIManager"):Open("CreationMode")
  end
end

function MiniContent_CreateSurvivalMode(bNeedReport)
  HasArchive = HasArchiveInList(0)
  if HasArchive then
    MiniLobbyFrameCenterLocalMap_OnClick(bNeedReport)
  else
    GetInst("UIManager"):Open("SurvivalMode")
  end
end

function HasArchiveInList(worldType)
  hasArchive = false
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, ARCHIVE_MAX do
    if i <= num then
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
      if worldInfo and CanShowArchive(worldInfo) and worldInfo.worldtype == worldType and worldInfo.worldid ~= 9999999 and worldInfo.worldid ~= 9999900 then
        hasArchive = true
        break
      end
    else
      break
    end
  end
  return hasArchive
end

function DeveloperDialogDialogFrameMapList_tableCellAtIndex(tableView, idx)
  print("DeveloperDialogDialogFrameMapList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("DeveloperDialog"):UpdateMapCell(tableView, idx)
end

function DeveloperDialogDialogFrameMapList_numberOfCellsInTableView(tableView)
  print("DeveloperDialogDialogFrameMapList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("DeveloperDialog"):MapCellCount(tableView)
end

function DeveloperDialogDialogFrameMapList_tableCellSizeForIndex(tableView, idx)
  print("DeveloperDialogDialogFrameMapList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("DeveloperDialog"):MapCellSize(tableView, idx)
end

function DeveloperDialogDialogFrameMapList_tableCellWillRecycle(tableView, cell)
  print("DeveloperDialogDialogFrameMapList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("DeveloperDialog"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame2AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame2AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame2AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame2AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame3AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame3AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame3AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame3AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame4AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame4AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame4AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame4AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame5AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame5AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame5AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame5AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame6AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame6AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame6AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame6AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame7AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame7AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame7AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame7AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame8AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame8AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame8AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame8AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame9AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame9AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame9AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame9AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame10AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame10AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame10AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame10AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end

function MapRecommendModelListModelFrame11AuthorList_tableCellAtIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellAtIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):UpdateAuthorList(tableView, idx)
end

function MapRecommendModelListModelFrame11AuthorList_numberOfCellsInTableView(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_numberOfCellsInTableView")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorCellCount(tableView, idx)
end

function MapRecommendModelListModelFrame11AuthorList_tableCellSizeForIndex(tableView, idx)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellSizeForIndex")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):AuthorSize(tableView, idx)
end

function MapRecommendModelListModelFrame11AuthorList_tableCellWillRecycle(tableView, cell)
  print("MapRecommendModelListModelFrame1AuthorList_tableCellWillRecycle")
  return GetInst("UIManager"):GetCtrl("MapRecommend"):CellWillRecycle(tableView, cell)
end
