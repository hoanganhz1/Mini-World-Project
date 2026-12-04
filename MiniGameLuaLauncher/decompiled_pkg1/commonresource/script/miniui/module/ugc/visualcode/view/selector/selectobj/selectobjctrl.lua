local SelectObjCtrl = Class("SelectObjCtrl", ClassList.UIBaseCtrl)

function SelectObjCtrl:Create(param)
  return ClassList.SelectObjCtrl.new(param)
end

function SelectObjCtrl:Init(param)
  self.super:Init(param)
  self.define = {
    btnfcg = {
      back = "onBackbtnClick",
      finsh = "onFinshbtnClick",
      show = "onShowbtnClick",
      add = "onAddbtnClick",
      hide = "onHidebtnClick",
      objattr = "onShowAttrFrameClick"
    }
  }
  self.m_selectdata = {}
end

function SelectObjCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SelectObjCtrl:Refresh()
  self.super:Refresh()
  local cfg = self.model:GetObjCfg()
  if cfg then
    self.view:SetTitle(cfg.classifyString)
    self.view:SetVewicon(cfg.classifyID)
  end
  local data = self.model:GetObjData()
  if data then
    local num = #data
    if num then
      if 0 < num then
        self.view.mainlist:setVirtual()
      end
      self.view.mainlist:setNumItems(num)
    end
  end
end

function SelectObjCtrl:Reset()
  self.super:Reset()
  TriggerObjLibMgr:SetSelectType(-1)
end

function SelectObjCtrl:OnRemove()
  self:UnRegisterEvent()
end

function SelectObjCtrl:RegisterEvent()
  self.m_eventkeys = {}
  for k, v in pairs(self.view.widgets) do
    self.m_eventkeys[k] = GetInst("MiniUIEventDispatcher"):addEventListener(v, UIEventType_Click, function(obj, context)
      if self.OnBtnClick then
        self:OnBtnClick(obj, context)
      end
    end)
  end
  self.m_renders = FuiRegCallBack(self.view.mainlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItemRenderer then
      self:OnItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.mainlist = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.mainlist, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick then
      self:OnItemClick(obj, context)
    end
  end)
end

function SelectObjCtrl:UnRegisterEvent()
  for k, v in pairs(self.m_eventkeys) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets[k], v)
  end
  if self.m_renders then
    FuiUnRegCallBack(self.view.mainlist, self.m_renders)
  end
  self.m_eventkeys = {}
  self.m_renders = nil
end

function SelectObjCtrl:OnBtnClick(obj, context)
  local item = tolua.cast(obj, "miniui.GObject")
  if item then
    local name = item:getName()
    local funname = self.define.btnfcg[name]
    if funname and self[funname] then
      local ret, str = pcall(self[funname], self)
      if not ret then
        print(str)
      end
    end
  end
end

function SelectObjCtrl:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    local def = self.model:GetObjData()[idx]
    if def then
      item:setCustomData(def)
      local curController = item:getController("c1")
      if def.add then
        curController:setSelectedIndex(1)
        local title = item:getChild("addtext")
        title:setText(def.resourceName)
      else
        curController:setSelectedIndex(0)
        local title = item:getChild("title")
        title:setText(def.resourceName)
        local menu = item:getChild("menu")
        menu:setVisible(false)
      end
    end
  end
end

function SelectObjCtrl:OnItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local data = item:getCustomData()
    if data and data.add then
      self:onAddbtnClick()
    else
      self.m_selectdata = item:getCustomData()
      GetInst("WorldObjDataManager"):SetCuritemSelectObj(self.m_selectdata)
      self.view:SetFinishBtnVisible(true)
      local type = self.model:GetCurTypeId()
      if type == 4 then
        self.view:SetObjEditorVisible(true)
      end
    end
  end
end

function SelectObjCtrl:onBackbtnClick()
  local param = self.model:GetIncomingParam()
  if param and param.callback then
    param.callback({})
  end
  GetInst("MiniUIManager"):CloseUI("SelectObjAutoGen", false)
end

function SelectObjCtrl:onFinshbtnClick()
  local param = self.model:GetIncomingParam()
  if param and param.callback then
    param.callback(self.m_selectdata)
  end
  GetInst("MiniUIManager"):CloseUI("SelectObjAutoGen", false)
end

function SelectObjCtrl:onAddbtnClick()
  self.view:SetObjEditorVisible(false)
  local type = self.model:GetCurTypeId()
  if type == 3 then
    LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_MOD)
    
    local function callback(ID)
      LivingToolMgr:setSelectObjIDFromMod(ID)
      LivingToolMgr:ClearPreviewMobVisible()
    end
    
    local param = {}
    local useLibrary = 4
    param.useLibrary = useLibrary
    param.callback = callback
    param.sstype = {modpacketid = "", modlib = false}
    GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
    LivingToolMgr:cancelSelect()
  end
  ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  GetInst("WorldObjDataManager"):CreateTriggerObj(type)
  SceneEditorShowCenterTip(GetS(300309), false, nil, true)
  self.view.mainlist:setSelectedIndex(-1)
  self.view:SetFinishBtnVisible(false)
end

function SelectObjCtrl:onShowbtnClick()
  self.view:SetObjEditorVisible(false)
  self.view:SwitchView(0)
end

function SelectObjCtrl:onHidebtnClick()
  self.view:SetObjEditorVisible(false)
  self.view:SwitchView(1)
end

function SelectObjCtrl:onShowAttrFrameClick()
  local type = self.model:GetCurTypeId()
  if type == 4 then
    local def = TriggerObjLibMgr:GetDisplayBoardByUUID(self.m_selectdata.uuid)
    OpenDisplayBoardPropertyView(def.mapid, def.uuid)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "MINI_ADVANCEDMODEACTOR_PROPERTYEDITOR", "-", "click")
  end
end

function SelectObjCtrl:RefreshObjList()
  self.model:ClearObjData()
  local data = self.model:GetObjData()
  if data then
    local num = #data
    if num then
      if 0 < num then
        self.view.mainlist:setVirtual()
      end
      self.view.mainlist:setNumItems(num)
      self.view.mainlist:setSelectedIndex(num - 1)
      self.m_selectdata = data[num]
      self.view:SetFinishBtnVisible(true)
      local type = self.model:GetCurTypeId()
      TriggerObjLibMgr:SaveByType(type)
    end
  end
  ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
end
