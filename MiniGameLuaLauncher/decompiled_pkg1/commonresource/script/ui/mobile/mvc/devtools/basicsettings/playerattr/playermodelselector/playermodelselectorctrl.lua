local PlayerModelSelectorCtrl = Class("PlayerModelSelectorCtrl", ClassList.UIBaseCtrl)

function PlayerModelSelectorCtrl:Create(param)
  return ClassList.PlayerModelSelectorCtrl.new(param)
end

function PlayerModelSelectorCtrl:Init(param)
  self.define.TabBtnCount = 10
  self.define.CellCount = 250
  self.define.CellWidth = 78
  self.define.CellHeight = 78
  self.define.CellOffsetX = 6
  self.define.CellOffsetY = 6
end

function PlayerModelSelectorCtrl:Start()
end

function PlayerModelSelectorCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self.model:SetScale(incomingParam.curScale)
  self.model:OrganizeTabList()
  self.model:SetAvatorDelBtnState(false)
  self.view:InitScaleSliderValue(incomingParam.curScale)
  self:UpdateView()
end

function PlayerModelSelectorCtrl:Reset()
  self.view:DetachActorBody()
end

function PlayerModelSelectorCtrl:CloseBtnOnClick()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnOkBtnClick then
    incomingParam.OnOkBtnClick("", 1)
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function PlayerModelSelectorCtrl:UpdateView()
  local curTabIndex = self.model:GetCurTabIndex()
  local curCellIndex = self.model:GetCurCellIndex()
  local tablist = self.model:GetTabList()
  local isDeleting = self.model:GetAvatorDelBtnState()
  local selectList = self.model:GetAvatorSelectList()
  local curScale = self.model:GetScale()
  local incomingParam = self.model:GetIncomingParam()
  self.view:UpdateView(curTabIndex, curCellIndex, tablist, isDeleting, selectList, curScale, incomingParam.changemgr and incomingParam.changemgr == 1)
end

function PlayerModelSelectorCtrl:TabBtnOnClick(index)
  index = index or this:GetClientID()
  self.model:SetCurTabIndex(index)
  self.model:SetCurCellIndex(1)
  self.model:SetAvatorDelBtnState(false)
  self:UpdateView()
end

function PlayerModelSelectorCtrl:CellOnClick(index)
  index = index or this:GetClientID()
  self.model:SetCurCellIndex(index)
  self:UpdateView()
end

function PlayerModelSelectorCtrl:OkBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose("ok")
end

function PlayerModelSelectorCtrl:OnClose(strType)
  local curTabIndex = self.model:GetCurTabIndex()
  local curCellIndex = self.model:GetCurCellIndex()
  local tablist = self.model:GetTabList()
  if strType and strType == "ok" then
    curTabIndex = self.model:GetCurTabIndex()
    curCellIndex = self.model:GetCurCellIndex()
    if 0 < curTabIndex and 0 < curCellIndex then
      local incomingParam = self.model:GetIncomingParam()
      if incomingParam and incomingParam.OnOkBtnClick then
        local modelID = self.model:GetCurModelID()
        local curScale = self.model:GetScale()
        incomingParam.OnOkBtnClick(modelID, curScale)
      end
    end
  end
end

function PlayerModelSelectorCtrl:SliderValueChanged()
  local curValue = this:GetValue()
  curValue = string.format("%.1f", curValue)
  curValue = tonumber(curValue)
  self.model:SetScale(curValue)
  self:UpdateView()
end

function PlayerModelSelectorCtrl:SliderLeftRightBtnClicked(bIsRight)
  local curValue = self.model:GetScale()
  curValue = string.format("%.1f", curValue)
  curValue = tonumber(curValue)
  if bIsRight and curValue < 2 then
    curValue = curValue + 0.1
  elseif 0.1 < curValue then
    curValue = curValue - 0.1
  end
  getglobal("PlayerModelSelectorScaleBar"):SetValue(curValue)
  self.model:SetScale(curValue)
  self:UpdateView()
end

function PlayerModelSelectorCtrl:AddAvatorBtnClick()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam.changemgr and incomingParam.changemgr == 1 then
    GetInst("UIManager"):Open("ShopCustomSkinEdit", {
      editType = 4,
      saveinmap = true,
      saveCallback = function()
        self:OnAvatorSave()
      end
    })
  else
    GetInst("UIManager"):Open("ShopCustomSkinEdit", {
      editType = 4,
      saveCallback = function()
        self:OnAvatorSave()
      end
    })
  end
end

function PlayerModelSelectorCtrl:OnAvatorSave()
  self:Refresh()
end

function PlayerModelSelectorCtrl:AvatorDelBtnOclick()
  local isDeleting = self.model:GetAvatorDelBtnState()
  isDeleting = not isDeleting
  self.model:SetAvatorDelBtnState(isDeleting)
  self:UpdateView()
end

function PlayerModelSelectorCtrl:AvatarSelectBtnOnClick()
  local index = this:GetParentFrame():GetClientID()
  local btnName = this:GetName()
  local normal = self.view:GetChild("Normal", this)
  local pushed = self.view:GetChild("PushedBG", this)
  local state = self.model:GetAvatorSelectState(index)
  self.model:SetAvatorSelectState(index, not state)
  self:UpdateView()
end

function PlayerModelSelectorCtrl:AvatorConfirmDelBtnOnClick()
  local selectList = self.model:GetAvatorSelectList()
  local selectEd = false
  local avatarPlugins = AvatarGetPlugins()
  local newAvatarPlugins = {}
  for i = 1, #selectList do
    if selectList[i] then
      selectEd = true
      break
    end
  end
  if selectEd then
    local incomingParam = self.model:GetIncomingParam()
    if incomingParam.changemgr and incomingParam.changemgr == 1 then
      local curTabIndex = self.model:GetCurTabIndex()
      local tablist = self.model:GetTabList()
      if tablist[curTabIndex] and tablist[curTabIndex].DefList then
        for i = 1, #selectList do
          if tablist[curTabIndex].DefList[i] then
            ChangeModelManager:removeAvatorByName(tablist[curTabIndex].DefList[i].id)
          end
        end
      end
      self.model:SetCurCellIndex(0)
    else
      for i = 1, #selectList do
        if selectList[i] then
          local saveId = "a" .. 30000 + avatarPlugins[i].id
          UIActorBodyManager:releaseAvatarIconBySaveId(saveId)
        else
          table.insert(newAvatarPlugins, avatarPlugins[i])
        end
      end
      self.model:SetCurCellIndex(0)
      AvatarSetPlugins(newAvatarPlugins)
    end
    self:Refresh()
    ShowGameTips(GetS(3992), 3)
  end
end
