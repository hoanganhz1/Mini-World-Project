local BackpackApi = ClassEx("BackpackApi", ClassList.TestCaseBase)

function BackpackApi:OnStart()
  self:NormalApi()
end

function BackpackApi:NormalApi()
  local isOK, startIndex, endIndex = GameVM.Backpack:getBackpackBarIDRange(BACKPACK_TYPE.SHORTCUT)
  self:SetIsSuccessEx(isOK == ErrorCode.OK)
  self:Log("getBackpackBarIDRange--SHORTCUT:", isOK == ErrorCode.OK)
  local bgStartIndex = 0
  local bgEndIndex = 0
  isOK, bgStartIndex, bgEndIndex = GameVM.Backpack:getBackpackBarIDRange(BACKPACK_TYPE.INVENTORY)
  self:SetIsSuccessEx(isOK == ErrorCode.OK)
  self:Log("getBackpackBarIDRange--INVENTORY:", isOK == ErrorCode.OK)
  isOK, startIndex, endIndex = GameVM.Backpack:getBackpackBarIDRange(BACKPACK_TYPE.EQUIP)
  self:SetIsSuccessEx(isOK == ErrorCode.OK)
  self:Log("getBackpackBarIDRange--EQUIP:", isOK == ErrorCode.OK)
  local isOKBS, size = GameVM.Backpack:getBackpackBarSize(BACKPACK_TYPE.SHORTCUT)
  self:SetIsSuccessEx(isOKBS == ErrorCode.OK and 0 < size)
  self:Log("getBackpackBarSize:", isOKBS == ErrorCode.OK and 0 < size)
  local snum = 0
  isOK, snum = GameVM.Backpack:addItem(self.CommTools:GetHostUin(), 445, 3)
  local fisOK, gsnum = GameVM.Backpack:getItemNumByBackpackBar(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY, 445)
  local fisOK1, gsnum1 = GameVM.Backpack:getItemNumByBackpackBar(self.CommTools:GetHostUin(), BACKPACK_TYPE.SHORTCUT, 445)
  local flag = isOK == ErrorCode.OK and fisOK == ErrorCode.OK and snum == 3 and (gsnum == 3 or gsnum1 == 3)
  self:SetIsSuccessEx(flag)
  self:Log("addItem:", flag)
  self:Log("getItemNumByBackpackBar:", flag)
  isOK = GameVM.Backpack:clearAllPack(self.CommTools:GetHostUin())
  fisOK = GameVM.Backpack:hasItemByBackpackBar(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY, 445)
  flag = fisOK ~= ErrorCode.OK
  self:SetIsSuccessEx(flag)
  self:Log("clearAllPack:", flag)
  local testItemId = 446
  local isOKSetItem = GameVM.Backpack:setGridItem(self.CommTools:GetHostUin(), bgStartIndex, testItemId, 10)
  local isOKGetItem, itemId, num = GameVM.Backpack:getGridItemID(self.CommTools:GetHostUin(), bgStartIndex)
  flag = isOKSetItem == ErrorCode.OK and isOKGetItem == ErrorCode.OK and itemId == testItemId and num == 10
  self:SetIsSuccessEx(flag)
  self:Log("setGridItem:", flag)
  self:Log("getGridItemID:", flag)
  local itemName = ""
  isOK, itemName = GameVM.Backpack:getGridItemName(self.CommTools:GetHostUin(), bgStartIndex)
  flag = isOK == ErrorCode.OK and itemName == "\231\180\171\232\141\167\231\159\191\231\159\179"
  self:SetIsSuccessEx(flag)
  self:Log("getGridItemName:", flag)
  isOK, num = GameVM.Backpack:getGridStack(self.CommTools:GetHostUin(), bgStartIndex)
  flag = isOK == ErrorCode.OK and num == 10
  self:SetIsSuccessEx(flag)
  self:Log("getGridStack:", flag)
  isOK, num = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgStartIndex)
  flag = isOK == ErrorCode.OK and num == 10
  self:SetIsSuccessEx(flag)
  self:Log("getGridNum:", flag)
  GameVM.Backpack:setGridItem(self.CommTools:GetHostUin(), bgEndIndex, 442, 8)
  local isHas = GameVM.Backpack:hasItemByBackpackBar(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY, 442)
  if isHas == ErrorCode.OK then
    local issc = GameVM.Backpack:moveGridItem(self.CommTools:GetHostUin(), bgEndIndex, bgEndIndex - 1, 3)
    isOK, num = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgEndIndex)
    local isOKMv, numMv = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgEndIndex - 1)
    flag = issc == ErrorCode.OK and isOK == ErrorCode.OK and isOKMv == ErrorCode.OK and num == 5 and numMv == 3
    self:Log("moveGridItem:", flag)
    self:SetIsSuccessEx(flag)
    issc = GameVM.Backpack:swapGridItem(self.CommTools:GetHostUin(), bgEndIndex, bgEndIndex - 1)
    isOK, num = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgEndIndex)
    isOKMv, numMv = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgEndIndex - 1)
    flag = issc == ErrorCode.OK and isOK == ErrorCode.OK and isOKMv == ErrorCode.OK and num == 3 and numMv == 5
    self:Log("swapGridItem:", flag)
    self:SetIsSuccessEx(flag)
  else
    self:Log("hasItemByBackpackBar: false or setGridItem false")
    self:SetIsSuccessEx(false)
  end
  local issc = GameVM.Backpack:removeGridItem(self.CommTools:GetHostUin(), bgStartIndex, 6)
  isOK, num = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgStartIndex)
  flag = isOK == ErrorCode.OK and issc == ErrorCode.OK and num == 4
  self:SetIsSuccessEx(flag)
  self:Log("removeGridItem:", flag)
  issc = GameVM.Backpack:removeGridItemByItemID(self.CommTools:GetHostUin(), 442)
  isOK, num = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgEndIndex)
  local isOK1, num1 = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgEndIndex - 1)
  flag = isOK == ErrorCode.OK and isOK1 == ErrorCode.OK and issc == ErrorCode.OK and num == 0 and num1 == 0
  self:SetIsSuccessEx(flag)
  self:Log("removeGridItemByItemID:", flag)
  local list = {}
  isOK, num, list = GameVM.Backpack:getBackpackBarValidList(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY)
  flag = isOK == ErrorCode.OK and num == 1 and list[1] == bgStartIndex
  self:SetIsSuccessEx(flag)
  self:Log("getBackpackBarValidList:", flag)
  isOK, num, list = GameVM.Backpack:getBackpackBarItemList(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY)
  flag = isOK == ErrorCode.OK and num == 1 and list[1] == 446
  self:SetIsSuccessEx(flag)
  self:Log("getBackpackBarItemList:", flag)
  issc = GameVM.Backpack:clearPack(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY)
  isOK, num = GameVM.Backpack:getGridNum(self.CommTools:GetHostUin(), bgStartIndex)
  flag = isOK == ErrorCode.OK and issc == ErrorCode.OK and num == 0
  self:SetIsSuccessEx(flag)
  self:Log("clearPack:", flag)
  isOK, num = GameVM.Backpack:calcSpaceNumForItem(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY, 442)
  flag = isOK == ErrorCode.OK and 0 < num
  self:SetIsSuccessEx(flag)
  self:Log("calcSpaceNumForItem:", flag)
  isOK = GameVM.Backpack:enoughSpaceForItem(self.CommTools:GetHostUin(), BACKPACK_TYPE.INVENTORY, 442, 1)
  flag = isOK == ErrorCode.OK
  self:SetIsSuccessEx(flag)
  self:Log("enoughSpaceForItem:", flag)
end

function BackpackApi:EquipApi()
end

function BackpackApi:Test()
end
