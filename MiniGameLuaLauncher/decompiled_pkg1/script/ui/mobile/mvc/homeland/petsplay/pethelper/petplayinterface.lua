function PetSelectListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetSelect"):TableCellAtIndex(index)
end

function PetSelectListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetSelect"):NumberOfCellsInTableView()
end

function PetSelectListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetSelect"):TableCellSizeForIndex(index)
end

function PetSelectListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetSelect"):TableCellWillRecycle(cell)
end

function PetSynthesisListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetSynthesis"):TableCellAtIndex(index)
end

function PetSynthesisListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetSynthesis"):NumberOfCellsInTableView()
end

function PetSynthesisListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetSynthesis"):TableCellSizeForIndex(index)
end

function PetSynthesisListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetSynthesis"):TableCellWillRecycle(cell)
end

function PetNestListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetNest"):TableCellAtIndex(index)
end

function PetNestListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetNest"):NumberOfCellsInTableView()
end

function PetNestListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetNest"):TableCellSizeForIndex(index)
end

function PetNestListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetNest"):TableCellWillRecycle(cell)
end

function PetMaterialsListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetMaterials"):TableCellAtIndex(index)
end

function PetMaterialsListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetMaterials"):NumberOfCellsInTableView()
end

function PetMaterialsListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetMaterials"):TableCellSizeForIndex(index)
end

function PetMaterialsListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetMaterials"):TableCellWillRecycle(cell)
end

function PetExploreListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):TableCellAtIndex(index)
end

function PetExploreListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetExplore"):NumberOfCellsInTableView()
end

function PetExploreListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):TableCellSizeForIndex(index)
end

function PetExploreListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetExplore"):TableCellWillRecycle(cell)
end

function PetExploreContentFoodListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):FoodTableCellAtIndex(index)
end

function PetExploreContentFoodListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetExplore"):FoodNumberOfCellsInTableView()
end

function PetExploreContentFoodListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):FoodTableCellSizeForIndex(index)
end

function PetExploreContentFoodListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function PetExploreContentMapInfoListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreAwardTableCellAtIndex(index)
end

function PetExploreContentMapInfoListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreAwardNumberOfCellsInTableView()
end

function PetExploreContentMapInfoListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreAwardTableCellSizeForIndex()
end

function PetExploreContentMapInfoListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreAwardTableCellWillRecycle(cell)
end

function PetAwardAwardListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardTableCellAtIndex(index)
end

function PetAwardAwardListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardNumberOfCellsInTableView()
end

function PetAwardAwardListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardTableCellSizeForIndex()
end

function PetAwardAwardListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardTableCellWillRecycle(cell)
end

function PetAwardReviewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardReviewTableCellAtIndex(index)
end

function PetAwardReviewListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardReviewNumberOfCellsInTableView()
end

function PetAwardReviewListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardReviewTableCellSizeForIndex(tableView, index)
end

function PetAwardReviewListView_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetAward"):AwardReviewTableCellWillRecycle(cell)
end

function PetExploreContentJourneyAwardDescAwardList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreRichAwardTableCellAtIndex(index)
end

function PetExploreContentJourneyAwardDescAwardList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreRichAwardNumberOfCellsInTableView()
end

function PetExploreContentJourneyAwardDescAwardList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreRichAwardTableCellSizeForIndex()
end

function PetExploreContentJourneyAwardDescAwardList_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("PetExplore"):ExploreRichAwardTableCellWillRecycle(cell)
end
