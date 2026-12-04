local GameBaseSettingFrameCtrl = ClassEx("GameBaseSettingFrameCtrl")

function GameBaseSettingFrameCtrl:Create(param)
  return ClassList.GameBaseSettingFrameCtrl.new(param)
end

function GameBaseSettingFrameCtrl:Init(param)
  self.define = {}
  self.incomingParam = param.incomingParam
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  self._EventList = self:EventTab()
  self.msgHandler:regByEventTab(self._EventList)
end

function GameBaseSettingFrameCtrl:Start()
  self:InitData()
  self:InitView()
end

function GameBaseSettingFrameCtrl:Refresh()
  GetInst("VisualCodeInterface"):HotFixMvcClass("GameBaseSettingFrameCtrl", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("GameBaseSettingFrameModel", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("GameBaseSettingFrameView", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("GameBaseSettingUIInterface", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingComponentBase", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingComponentNoTitle", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingComponentShowHide", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemBase", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemChooseList", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemChooseListList", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemChooseListLock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemFlatTitle", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemInputText", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemIntrodution", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemMinAndMax", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemMultiSelect", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemPicture", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemGrid", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemQuickBtn", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemRename", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemShowHide", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemSlider", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemSliderAndLock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemSliderPoly", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemSwitchButton", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemSwitchButtonList", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemTurnTo", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemTeam", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingNumberInput", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingMenuTips", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("SettingItemColor", true)
  self.view:Refresh()
end

function GameBaseSettingFrameCtrl:Reset()
  GetInst("GameBaseSettingUIInterface"):ReleaseCombobox()
  GetInst("GameBaseSettingUIInterface"):ReleaseTip()
  GetInst("GameBaseSettingUIInterface"):ReleaseMessageBox()
  if RankSetData then
    RankSetData:FullshData()
  end
  if EnvSetData then
    EnvSetData:FullshData()
  end
end

function GameBaseSettingFrameCtrl:OnRemove()
  self.msgHandler:unregByEventTab(self._EventList)
  self:UnRegisterEvent()
  self.view:OnRemove()
  GetInst("GameBaseSettingUIInterface"):ReleaseCombobox()
  GetInst("GameBaseSettingUIInterface"):ReleaseTip()
  GetInst("GameBaseSettingUIInterface"):ReleaseMessageBox()
end

function GameBaseSettingFrameCtrl:InitData()
end

function GameBaseSettingFrameCtrl:InitView()
  self.view:InitView(self.model)
end

function GameBaseSettingFrameCtrl:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.GameSetting_RefreshMain] = function(...)
      self.view:RefreshContentList()
    end,
    [GameBaseSettingUIDef.common.GameSetting_RefreshBranch] = function(eventName, param)
      self.view:RefreshBranchList()
    end,
    [GameBaseSettingUIDef.common.GameSetting_SwitchToMain] = function(...)
      self.view:ShowContentList()
      self.view:RefreshContentList()
    end,
    [GameBaseSettingUIDef.common.GameSetting_SwitchToBranch] = function(eventName, param)
      local curLayer = self.model:GetCurLayer()
      if param.isBack then
        if curLayer == GameBaseSettingUtils.Layer.LAYER_2 then
          self.model:SetCurLayer(GameBaseSettingUtils.Layer.LAYER_1)
          param.detailView = self.model:GetLastBranchConfig()
          param.param = self.model:GetLastBranchParam()
        end
      elseif curLayer == GameBaseSettingUtils.Layer.ROOT then
        self.model:SetCurLayer(GameBaseSettingUtils.Layer.LAYER_1)
      elseif curLayer == GameBaseSettingUtils.Layer.LAYER_1 then
        self.model:SetCurLayer(GameBaseSettingUtils.Layer.LAYER_2)
        self.model:SetLastBranchConfig()
        self.model:SetLastBranchParam()
      end
      if param and param.detailView then
        self.model:SetCurBranchConfig(param.detailView)
        self.model:SetCurBranchParam(param.param)
        self.view:ShowBranchList()
      end
    end,
    [GameBaseSettingUIDef.common.GameSetting_ScrollToBottom] = function(eventName, param)
      self.view:ScrollToBottom()
    end,
    [GameBaseSettingUIDef.common.GameSetting_ShowTip] = function(eventName, param)
      self.view:ShowMenuTips(param)
    end,
    [GameBaseSettingUIDef.common.GameSetting_ListTouchable] = function(eventName, param)
      self.view:SetContentListTouchable(param)
    end,
    [GameBaseSettingUIDef.common.GameSetting_BranchOperEnable] = function(eventName, param)
      self.view:SetBranchOperEnable(param)
    end,
    [GameBaseSettingUIDef.common.GameSetting_MainVisible] = function(eventName, visible)
      self.view.root:setVisible(visible)
    end
  }
  return switch
end

function GameBaseSettingFrameCtrl:UnRegisterEvent()
end
