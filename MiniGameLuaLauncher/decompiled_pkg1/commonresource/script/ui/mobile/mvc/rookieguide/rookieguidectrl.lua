local RookieGuideCtrl = Class("RookieGuideCtrl", ClassList.UIBaseCtrl)

function RookieGuideCtrl:Create(param)
  return ClassList.RookieGuideCtrl.new(param)
end

function RookieGuideCtrl:Init(param)
  self.define = {
    plot = {
      {
        npcname = "\232\138\177\229\176\143\230\165\188",
        content = "\230\172\162\232\191\142\230\157\165\229\136\176\232\191\183\230\139\137\230\152\159\239\188\129\229\166\174\229\166\174\232\191\183\232\183\175\228\186\134\239\188\140\228\189\160\230\132\191\230\132\143\233\128\129\229\165\185\229\155\158\229\174\182\229\144\151\239\188\159",
        btn = "\229\165\189\231\154\132"
      },
      {
        npcname = "\232\138\177\229\176\143\230\165\188",
        content = "\228\187\187\229\138\161\231\187\147\230\157\159\228\187\165\229\144\142\239\188\140\228\188\154\233\128\129\231\187\153\228\189\160\229\133\141\232\180\185\231\154\132\232\175\149\231\142\169\231\154\174\232\130\164\229\143\175\228\187\165\233\162\134\229\143\150\229\147\166\239\188\129",
        btn = "\231\187\167\231\187\173",
        skin1 = "ui/mobile/texture0/battlepass/draw/img_hand_lottery.png",
        skin2 = "ui/roleicons/1.png",
        skin3 = "ui/roleicons/3.png"
      },
      {
        npcname = "\232\138\177\229\176\143\230\165\188",
        content = "\232\183\175\228\184\138\230\136\145\228\188\154\230\149\153\228\189\160\228\184\128\228\186\155\229\159\186\230\156\172\231\159\165\232\175\134\239\188\140\232\174\169\228\189\160\229\143\175\228\187\165\233\161\186\229\136\169\231\154\132\233\128\154\232\191\135\232\128\131\233\170\140\239\188\129",
        btn = "\229\165\189\231\154\132"
      },
      {
        npcname = "\232\138\177\229\176\143\230\165\188",
        content = "\229\183\166\232\190\185\230\156\137\228\184\128\233\129\147\233\151\168\230\140\161\228\189\143\228\186\134\229\142\187\232\183\175\239\188\140\229\142\187\230\137\147\229\188\128\229\188\128\229\133\179\239\188\140\233\151\168\228\188\154\232\135\170\229\138\168\230\137\147\229\188\128\239\188\129",
        btn = "\231\187\167\231\187\173"
      },
      {
        npcname = "\232\138\177\229\176\143\230\165\188",
        content = "\232\174\169\230\136\145\228\187\172\228\189\191\231\148\168\229\136\154\230\137\141\232\142\183\229\190\151\231\154\132\230\156\168\229\157\151\228\191\174\232\161\165\229\165\189\230\156\168\230\161\165\232\191\135\230\178\179\229\144\167\239\188\129",
        btn = "\229\165\189\231\154\132"
      }
    },
    task = {
      {
        title = "\228\187\187\229\138\161\228\184\128",
        endTitle = "\229\183\178\229\174\140\230\136\144",
        name = "\229\184\174\229\166\174\229\166\174\229\188\128\233\151\168",
        content = "\231\155\180\232\181\176\232\183\179\232\191\135\230\156\168\230\161\169\239\188\140\231\169\191\232\191\135\229\176\143\230\178\159\239\188\140\230\137\147\229\188\128\229\188\128\229\133\179\233\151\168\229\176\177\230\137\147\229\188\128\229\149\166\239\188\129",
        progress = "\230\137\147\229\188\128\229\188\128\229\133\179\239\188\136@1/1\239\188\137",
        finish = "                                             \228\187\187\229\138\161\228\184\128:\229\184\174\229\166\174\229\166\174\229\188\128\233\151\168"
      },
      {
        title = "\228\187\187\229\138\161\228\186\140",
        endTitle = "\229\183\178\229\174\140\230\136\144",
        name = "\229\143\150\229\190\151\230\156\168\229\157\151",
        content = "\229\137\141\230\150\185\230\156\137\228\184\128\229\186\167\230\156\168\230\161\165\231\148\177\228\186\142\229\185\180\228\185\133\229\164\177\228\191\174\239\188\140\233\156\128\232\166\129\228\189\160\229\142\187\230\151\129\232\190\185\230\160\145\228\184\138\229\143\150\228\184\164\229\157\151\230\156\168\229\157\151\239\188\140\229\165\189\228\191\174\232\161\165\230\156\168\230\161\165\229\184\174\229\138\169\229\166\174\229\166\174\232\191\135\230\178\179\239\188\129",
        progress = "\230\156\168\229\157\151\239\188\136@1/2\239\188\137",
        finish = "                                             \228\187\187\229\138\161\228\186\140:\229\143\150\229\190\151\230\156\168\229\157\151"
      },
      {
        title = "\228\187\187\229\138\161\228\184\137",
        endTitle = "\229\183\178\229\174\140\230\136\144",
        name = "\229\135\187\232\180\165\233\135\142\228\186\186",
        content = "\233\135\142\228\186\186\233\149\135\229\174\136\231\157\128\232\191\153\229\186\167\233\147\129\233\151\168\239\188\140\230\137\147\229\188\128\233\147\129\233\151\168\230\137\141\232\131\189\233\128\129\229\166\174\229\166\174\229\155\158\229\174\182\239\188\140\232\175\183\230\139\190\229\143\150\231\174\177\229\173\144\233\135\140\231\154\132\232\163\133\229\164\135\239\188\140\229\135\187\232\180\165\233\135\142\228\186\186\230\137\147\229\188\128\233\147\129\233\151\168\239\188\129",
        progress = "\229\135\187\232\180\165\233\135\142\228\186\186\239\188\136@1/1\239\188\137",
        finish = "                                              \228\187\187\229\138\161\228\184\137:\229\135\187\232\180\165\233\135\142\228\186\186"
      },
      {
        title = "\228\187\187\229\138\161\229\155\155",
        endTitle = "\229\183\178\229\174\140\230\136\144",
        name = "\233\128\129\229\166\174\229\166\174\229\155\158\229\174\182",
        content = "\228\189\191\231\148\168\229\136\154\230\137\141\230\137\147\232\180\165\233\135\142\228\186\186\230\141\161\229\136\176\231\154\132\229\176\143\230\156\168\230\163\141*3\227\128\129\229\178\169\231\159\179\229\157\151*1\239\188\140\229\136\176\229\183\165\228\189\156\229\143\176\229\136\182\228\189\156\228\184\128\228\184\170\229\188\128\229\133\179\239\188\140\230\148\190\229\156\168\233\151\170\233\135\145\229\157\151\228\184\138\230\137\147\229\188\128\233\151\168\233\128\129\229\166\174\229\166\174\229\155\158\229\174\182\239\188\129",
        progress = "\229\136\182\228\189\156\229\188\128\229\133\179\239\188\136@1/1\239\188\137",
        finish = "                                              \228\187\187\229\138\161\229\155\155:\233\128\129\229\166\174\229\166\174\229\155\158\229\174\182"
      }
    },
    uiName = "RookieGuide"
  }
  self.state = nil
  self.step = nil
  self.tipLv = nil
  self.taskCondition = {}
  self.guideTb = {
    {show = true, step = 0},
    {show = true, step = 0},
    {show = true, step = 0},
    index = 0
  }
end

function RookieGuideCtrl:Start()
  getglobal("RookieGuideDirect"):setUpdateTime(0.07)
  getglobal("NewPCGuideOperateFrame"):setUpdateTime(0.07)
  getglobal("NewGuideTargetFrame"):setUpdateTime(0.05)
end

function RookieGuideCtrl:Refresh(param)
  self.view:Refresh(param)
end

function RookieGuideCtrl:showType(tb)
  self:Refresh()
  self.state = tb
  if tb.type == 4 then
    self.step = 0
    self.taskData = {}
  elseif tb.type == 2 then
    if GetClientInfo():isPC() and ClientCurGame and not ClientCurGame:isOperateUI() then
      ClientCurGame:setOperateUI(true)
    end
    self.step = tb.index
  end
  self.view:showType(tb, self.define)
end

function RookieGuideCtrl:getStep()
  return self.step
end

function RookieGuideCtrl:PlotBtnOnClick()
  if self.state and self.state.type == 1 then
    if self.state.index < 4 then
      self:showType({
        type = 1,
        index = self.state.index + 1
      })
    elseif self.state.index == 4 then
      self:showType({type = 2, index = 1})
    end
  end
end

function RookieGuideCtrl:TaskBtnOnClick()
  local obj = getglobal("RookieGuideTaskTaskDescTitle")
  if obj:IsShown() then
    self:showType({
      type = 3,
      index = self.state.index,
      condition = self.taskCondition
    })
    if self.state.index == 1 then
      standReportEvent("3801", "NEWPLAYER_MAP_TASKONE", "Accept", "click")
      standReportEvent("3801", "NEWPLAYER_MAP_TASKONE", "Process", "view")
    elseif self.state.index == 2 then
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTWO", "Accept", "click")
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTWO", "Process", "view")
    elseif self.state.index == 3 then
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTREE", "Accept", "click")
      standReportEvent("3801", "NEWPLAYER_MAP_TASKTREE", "Process", "view")
    elseif self.state.index == 4 then
      standReportEvent("3801", "NEWPLAYER_MAP_TASKFOUR", "Accept", "click")
      standReportEvent("3801", "NEWPLAYER_MAP_TASKFOUR", "Process", "view")
    end
  else
    GetInst("UIManager"):Hide("RookieGuide")
    self:Refresh()
  end
  if ClientCurGame and ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(false)
  end
end

function RookieGuideCtrl:IndicateBtnOnClick()
  self:showType({
    type = 2,
    index = self.state.index,
    condition = self.taskCondition
  })
  if self.state.index == 1 then
    standReportEvent("3801", "NEWPLAYER_MAP_TASKONE", "Process", "click")
  elseif self.state.index == 2 then
    standReportEvent("3801", "NEWPLAYER_MAP_TASKTWO", "Process", "click")
  elseif self.state.index == 3 then
    standReportEvent("3801", "NEWPLAYER_MAP_TASKTREE", "Process", "click")
  elseif self.state.index == 4 then
    standReportEvent("3801", "NEWPLAYER_MAP_TASKFOUR", "Process", "click")
  end
  if ClientCurGame and not ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(true)
  end
end

function RookieGuideCtrl:RookieGuideDirect_OnUpdate()
  if self.state and self.state.type == 4 then
    self.view:RookieGuideDirect_OnUpdate()
  end
end

function RookieGuideCtrl:OnEvent(data)
  if data then
    DebugTools.printTable(data, "data")
  end
end

function RookieGuideCtrl:setTaskCondition(id, data)
  self.taskCondition[id] = data
  self:showType({
    type = self.state.type,
    index = self.state.index,
    condition = self.taskCondition
  })
end

function RookieGuideCtrl:getTaskCondition(id)
  return self.taskCondition[id]
end

local PointArrow2AddOffset = 0
local PointArrow2PosX = 0
local PointArrow2PosY = 0
local PointArrow2Speed = -4
local GuideTargetArrowInitOffset = 0
local GuideTargetArrowOffsetRatio = 0
local t_GuideArrowAddOffsetX = {
  2,
  -2,
  2,
  -2
}
local t_GuideArrowAddOffsetY = {
  2,
  2,
  -2,
  -2
}

function RookieGuideCtrl:SetPcOperatePointArrow2Info(posX, posY, relativePoint)
  PointArrow2PosX = posX
  PointArrow2PosY = posY
  getglobal("NewPCGuideOperateFramePointArrow2"):Show()
  getglobal("NewPCGuideOperateFrame"):SetClientString(relativePoint)
  getglobal("NewPCGuideOperateFramePointArrow2"):SetPoint("topleft", "PCGuideOperateFrame", relativePoint, posX, posY)
end

function RookieGuideCtrl:SetPcOperateTip(content, isUp, soundsIdx)
  if isUp == nil or not isUp then
    getglobal("NewPCGuideOperateFrameTips"):SetPoint("bottom", "NewPCGuideOperateFrame", "bottom", 0, -70)
  else
    getglobal("NewPCGuideOperateFrameTips"):SetPoint("bottom", "NewPCGuideOperateFrame", "bottom", 0, -180)
  end
  local name = GetS(820)
  if GetNoviceGuideNpcId() == 3840 then
    name = GetS(821)
  end
  content = ReplaceContent2Name(content, name)
  getglobal("NewPCGuideOperateFrameTipsContent"):SetText(content)
  if not getglobal("NewPCGuideOperateFrame"):IsShown() then
    getglobal("NewPCGuideOperateFrame"):Show()
  end
  if soundsIdx ~= nil then
  end
end

function RookieGuideCtrl:PCGuideOperateFrame_OnLoad()
end

function RookieGuideCtrl:PCGuideOperateFrame_OnUpdate()
  if getglobal("NewPCGuideOperateFramePointArrow2"):IsShown() then
    PointArrow2AddOffset = PointArrow2AddOffset + PointArrow2Speed
    if PointArrow2AddOffset <= -28 then
      PointArrow2Speed = 8
    elseif 0 <= PointArrow2AddOffset then
      PointArrow2Speed = -4
    end
    local relativePoint = getglobal("NewPCGuideOperateFrame"):GetClientString()
    getglobal("NewPCGuideOperateFramePointArrow2"):SetPoint("topleft", "NewPCGuideOperateFrame", relativePoint, PointArrow2PosX, PointArrow2AddOffset + PointArrow2PosY)
  end
end

function RookieGuideCtrl:GuideTargetFrame_OnUpdate()
  local offsetY = getglobal("NewGuideTargetFrameSonArrow1"):GetAnchorOffsetY() + t_GuideArrowAddOffsetY[1]
  if offsetY >= -(GuideTargetArrowInitOffset - 12) then
    t_GuideArrowAddOffsetX[1] = -1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[2] = 1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[3] = -1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[4] = 1 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetY[1] = -1
    t_GuideArrowAddOffsetY[2] = -1
    t_GuideArrowAddOffsetY[3] = 1
    t_GuideArrowAddOffsetY[4] = 1
  elseif offsetY <= -GuideTargetArrowInitOffset then
    t_GuideArrowAddOffsetX[1] = 2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[2] = -2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[3] = 2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[4] = -2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetY[1] = 2
    t_GuideArrowAddOffsetY[2] = 2
    t_GuideArrowAddOffsetY[3] = -2
    t_GuideArrowAddOffsetY[4] = -2
  end
  for i = 1, 4 do
    local arrow = getglobal("NewGuideTargetFrameSonArrow" .. i)
    local offsetY1 = arrow:GetAnchorOffsetY() + t_GuideArrowAddOffsetY[i]
    local offsetX1 = arrow:GetAnchorOffsetX() + t_GuideArrowAddOffsetX[i]
    arrow:SetPoint("center", "NewGuideTargetFrameSon", "center", offsetX1, offsetY1)
  end
end

function RookieGuideCtrl:GuideTargetFrame_OnClick()
  local index = self.guideTb.index
  if index == 1 then
    if self.guideTb[index].step == 1 then
      if GetClientInfo():isMobile() then
        self:HideGuidTip()
        self.guideTb[index].show = false
      else
        self:IncGuildTip()
      end
      press_btn("StorageRightBoxStorageItem1")
    else
      self:HideGuidTip()
      self.guideTb[index].show = false
      press_btn("ToolShortcut1")
    end
  elseif index == 2 then
    if self.guideTb[index].step == 1 then
      if GetClientInfo():isMobile() then
        self:IncGuildTip()
        self:IncGuildTip()
      else
        self:IncGuildTip()
      end
      press_btn("StorageRightBoxStorageItem1")
    elseif self.guideTb[index].step == 2 then
      self:IncGuildTip()
      press_btn("ToolShortcut1")
    elseif self.guideTb[index].step == 3 then
      if GetClientInfo():isMobile() then
        self:HideGuidTip()
        self.guideTb[index].show = false
      else
        self:IncGuildTip()
      end
      press_btn("StorageRightBoxStorageItem2")
    elseif self.guideTb[index].step == 4 then
      self:IncGuildTip()
      press_btn("ToolShortcut2")
    elseif self.guideTb[index].step == 5 then
      self:IncGuildTip()
      press_btn("PlayMainFrameBackpack")
    elseif self.guideTb[index].step == 6 then
      press_btn("RoleFrameShortcutGrid2")
      self:IncGuildTip()
    elseif self.guideTb[index].step == 7 then
      self:HideGuidTip()
      self.guideTb[index].show = false
      if GetClientInfo():isMobile() then
        if getglobal("MItemTipsFramePlaceBtn"):IsShown() then
          press_btn("MItemTipsFramePlaceBtn")
        else
        end
      else
        press_btn("RoleFrameEquipGrid2")
      end
    end
  elseif index == 3 then
    if self.guideTb[index].step == 1 then
      self:IncGuildTip()
      local index = self.guideTb[index].paramIndex + 1
      press_btn("CraftNormalProductBoxBtn" .. index)
    elseif self.guideTb[index].step == 2 then
      self:IncGuildTip()
      press_btn("CraftMakeBtn")
      self:setTaskCondition(4, 1)
    elseif self.guideTb[index].step == 3 then
      TemplateCloseBtn_OnClick("CraftCloseBtn")
      press_btn("CraftCloseBtn")
      self:HideGuidTip()
    elseif self.guideTb[index].step == 4 then
      self:HideGuidTip()
      self.guideTb[index].show = false
      GridButtonTemplate2_OnMouseDown_PC(1002, "ToolShortcut2")
    end
  end
end

function RookieGuideCtrl:SetGuideArrowPoint(posX, posY, offsetX, offsetY, relativePointType)
  getglobal("NewGuideTargetFrameSon"):SetSize(2 * offsetX, 2 * offsetY)
  if relativePointType == nil then
    relativePointType = "topleft"
  end
  getglobal("NewGuideTargetFrameSon"):SetPoint("center", "NewGuideOperateFrame", relativePointType, posX, posY)
  getglobal("NewGuideTargetFrameSonArrow1"):SetPoint("center", "NewGuideTargetFrameSon", "center", -offsetX, -offsetY)
  getglobal("NewGuideTargetFrameSonArrow2"):SetPoint("center", "NewGuideTargetFrameSon", "center", offsetX, -offsetY)
  getglobal("NewGuideTargetFrameSonArrow3"):SetPoint("center", "NewGuideTargetFrameSon", "center", -offsetX, offsetY)
  getglobal("NewGuideTargetFrameSonArrow4"):SetPoint("center", "NewGuideTargetFrameSon", "center", offsetX, offsetY)
  GuideTargetArrowInitOffset = offsetY
  GuideTargetArrowOffsetRatio = math.floor(offsetX / offsetY)
  
  local function InitGuideArrowAddOffset()
    t_GuideArrowAddOffsetX[1] = 2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[2] = -2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[3] = 2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetX[4] = -2 * GuideTargetArrowOffsetRatio
    t_GuideArrowAddOffsetY[1] = 2
    t_GuideArrowAddOffsetY[2] = 2
    t_GuideArrowAddOffsetY[3] = -2
    t_GuideArrowAddOffsetY[4] = -2
  end
  
  InitGuideArrowAddOffset()
  getglobal("NewGuideTargetFrame"):setInputTransparent(false)
  getglobal("NewGuideTargetFrameSon"):setInputTransparent(false)
  if not getglobal("NewGuideTargetFrame"):IsShown() then
    getglobal("NewGuideTargetFrame"):Show()
  end
end

function RookieGuideCtrl:ShowGuidTip(param)
  local index = self.guideTb.index
  local tip = "\232\175\183\230\140\137\230\143\144\231\164\186\230\147\141\228\189\156"
  if index == 1 then
    if self.guideTb[index].step == 1 then
      if GetClientInfo():isMobile() then
        self:SetPcOperatePointArrow2Info(55, -640, "bottom")
        self:SetGuideArrowPoint(75, -530, 55, 55, "bottom")
      else
        self:SetPcOperatePointArrow2Info(55, -670, "bottom")
        self:SetGuideArrowPoint(75, -510, 55, 55, "bottom")
      end
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 2 then
      self:SetPcOperatePointArrow2Info(-220, -150, "bottom")
      self:SetGuideArrowPoint(-200, -40, 55, 55, "bottom")
      self:SetPcOperateTip(tip, true, 9)
    end
  elseif index == 2 then
    if self.guideTb[index].step == 1 then
      if GetClientInfo():isMobile() then
        self:SetPcOperatePointArrow2Info(55, -640, "bottom")
        self:SetGuideArrowPoint(75, -530, 55, 55, "bottom")
      else
        self:SetPcOperatePointArrow2Info(55, -620, "bottom")
        self:SetGuideArrowPoint(75, -510, 55, 55, "bottom")
      end
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 2 then
      self:SetPcOperatePointArrow2Info(-220, -150, "bottom")
      self:SetGuideArrowPoint(-200, -40, 55, 55, "bottom")
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 3 then
      if GetClientInfo():isMobile() then
        self:SetPcOperatePointArrow2Info(135, -640, "bottom")
        self:SetGuideArrowPoint(155, -530, 55, 55, "bottom")
      else
        self:SetPcOperatePointArrow2Info(135, -620, "bottom")
        self:SetGuideArrowPoint(155, -510, 55, 55, "bottom")
      end
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 4 then
      self:SetPcOperatePointArrow2Info(-160, -150, "bottom")
      self:SetGuideArrowPoint(-140, -40, 55, 55, "bottom")
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 5 then
      if GetClientInfo():isMobile() then
        self:SetPcOperatePointArrow2Info(237, -150, "bottom")
        self:SetGuideArrowPoint(257, -40, 55, 55, "bottom")
      else
        self:SetPcOperatePointArrow2Info(237, -150, "bottom")
        self:SetGuideArrowPoint(257, -40, 55, 55, "bottom")
      end
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 6 then
      if GetClientInfo():isMobile() then
        self:SetPcOperatePointArrow2Info(-232, -184, "bottom")
        self:SetGuideArrowPoint(-212, -94, 55, 55, "bottom")
      else
        self:SetPcOperatePointArrow2Info(-232, -184, "bottom")
        self:SetGuideArrowPoint(-212, -94, 55, 55, "bottom")
      end
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 7 then
      self:SetPcOperatePointArrow2Info(-424, -494, "bottom")
      self:SetGuideArrowPoint(-404, -404, 55, 55, "bottom")
      self:SetPcOperateTip(tip, true, 9)
    end
  elseif index == 3 then
    if self.guideTb[index].step == 1 then
      param.index = param.index or 0
      self.guideTb[index].paramIndex = param.index
      local x = param.index % 4
      local y = math.floor(param.index / 4)
      if GetClientInfo():isMobile() then
        self:SetPcOperatePointArrow2Info(-391 + x * 80, -572 + y * 80, "bottom")
        self:SetGuideArrowPoint(-371 + x * 80, -482 + y * 80, 55, 55, "bottom")
      else
        self:SetPcOperatePointArrow2Info(-391 + x * 80, -572 + y * 80, "bottom")
        self:SetGuideArrowPoint(-371 + x * 80, -482 + y * 80, 55, 55, "bottom")
      end
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 2 then
      if GetClientInfo():isMobile() then
        self:SetPcOperatePointArrow2Info(381, -200, "bottom")
        self:SetGuideArrowPoint(401, -110, 110, 55, "bottom")
      else
        self:SetPcOperatePointArrow2Info(381, -200, "bottom")
        self:SetGuideArrowPoint(401, -110, 110, 55, "bottom")
      end
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 3 then
      self:SetPcOperatePointArrow2Info(504, -720, "bottom")
      self:SetGuideArrowPoint(524, -630, 55, 55, "bottom")
      self:SetPcOperateTip(tip, true, 9)
    elseif self.guideTb[index].step == 4 then
      self:SetPcOperatePointArrow2Info(-160, -150, "bottom")
      self:SetGuideArrowPoint(-140, -40, 55, 55, "bottom")
      self:SetPcOperateTip(tip, true, 9)
    end
  end
end

function RookieGuideCtrl:HideGuidTip()
  getglobal("NewPCGuideOperateFrame"):Hide()
  getglobal("NewGuideTargetFrame"):Hide()
end

function RookieGuideCtrl:IncGuildTip(param)
  local index = self.guideTb.index
  if index ~= 0 then
    self.guideTb[index].step = self.guideTb[index].step + 1
    self:ShowGuidTip(param)
  end
end

function RookieGuideCtrl:ResetGuildTip()
  self.tipLv = 0
end
