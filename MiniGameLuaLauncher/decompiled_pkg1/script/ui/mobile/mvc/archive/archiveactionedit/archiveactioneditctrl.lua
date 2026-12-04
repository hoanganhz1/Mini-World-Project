local ArchiveActionEditCtrl = Class("ArchiveActionEditCtrl", ClassList.UIBaseCtrl)

function ArchiveActionEditCtrl:Create(param)
  return ClassList.ArchiveActionEditCtrl.new(param)
end

function ArchiveActionEditCtrl:Init(param)
  self.param = param
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
  self.define.tabNum = 2
  self.define.musicList = {
    9,
    49,
    50,
    51,
    52,
    53,
    54,
    55,
    56,
    48
  }
  self.define.TeamModeNameId = {
    GetS(34160),
    GetS(34161),
    GetS(34162),
    GetS(34163)
  }
end

function ArchiveActionEditCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.param = self.model:GetIncomingParam()
  UITemplateBaseFuncMgr:registerFunc("ArchiveActionEditHelpBtn", function()
    self:HelpBtnClicked()
  end)
  UITemplateBaseFuncMgr:registerFunc("ArchiveActionEditCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self:UIInit()
end

function ArchiveActionEditCtrl:UIInit()
  for i = 1, self.define.tabNum do
    local tabBtnInfo = self.model:LeftTabBtnInfo(i)
    self.view:SetLeftTab(i, tabBtnInfo.nameId, tabBtnInfo.name)
  end
end

function ArchiveActionEditCtrl:SelectLeftTab(index)
  for i = 1, self.define.tabNum do
    local tabBtnInfo = self.model:LeftTabBtnInfo(i)
    if i == index then
      self.view:SelectLeftTab(i, tabBtnInfo.name)
    else
      self.view:DeselectLeftTab(i, tabBtnInfo.name)
    end
  end
  if index == 1 or index == 2 then
    GetInst("UIManager"):Open("BasicActions", self.param)
    self.view:SetBasicSettingsBtns(false)
    GetInst("UIManager"):GetCtrl("BasicActions"):Show()
    GetInst("UIManager"):GetCtrl("BasicActions"):ChageParentTab(index)
  else
    GetInst("UIManager"):GetCtrl("BasicActions"):Hide()
    GetInst("UIManager"):Close("BasicActions")
    self.view:SetBasicSettingsBtns(true)
  end
end

function ArchiveActionEditCtrl:leftTabBtnClicked()
  local index = this:GetClientID()
  self:SelectLeftTab(index)
end

function ArchiveActionEditCtrl:Refresh()
  self.param = self.model:GetIncomingParam()
  local index = self.model:GetLeftTabBtnsIndex()
  if index == 0 then
    self:SelectLeftTab(1)
  else
    self:SelectLeftTab(index)
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ArchiveActionEditCtrl", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:CloseBtnClicked()
      end
    }, true, true)
  end
end

function ArchiveActionEditCtrl:OpenResourceCenter()
  local function callBack(data, curType)
    if data and data.filename then
      local seatData = ARMotionCapture:GetSingleMotionData(data.filename, nil)
      
      GetInst("UIManager"):GetCtrl("BasicActions"):RefreshCurSeatData(seatData)
    end
  end
  
  local param = {
    callBack = callBack,
    importType = "motion",
    motionType = {
      [MotionDataType.GROUP] = true
    }
  }
  GetInst("UIManager"):Open("FullyCustomModelImport", param)
end

function ArchiveActionEditCtrl:CloseBtnClicked()
  GetInst("UIManager"):GetCtrl("BasicActions"):Hide()
  GetInst("UIManager"):Close("BasicActions")
  GetInst("UIManager"):Close(self.define.uiName)
end

function ArchiveActionEditCtrl:HelpBtnClicked()
  getglobal("CommonHelpFrame1TitleName"):SetText(GetS(20375))
  getglobal("CommonHelpFrame1BoxContent"):SetText(GetS(20376), 61, 69, 70)
  getglobal("CommonHelpFrame1"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("CommonHelpFrame1", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        getglobal("CommonHelpFrame1"):Hide()
      end
    }, true, true)
  end
end
