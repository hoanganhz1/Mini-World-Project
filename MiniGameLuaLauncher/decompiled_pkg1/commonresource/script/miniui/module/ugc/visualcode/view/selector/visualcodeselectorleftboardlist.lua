local VisualCodeSelectorLeftBoardList = ClassEx("VisualCodeSelectorLeftBoardList")
local DataConfig
DataConfig = {
  [VisualCodeDef.selectorResource.broadcast] = {
    title = GetS(300197),
    nodatacontr = 0,
    menuenable = true,
    GetData = function(_)
      local ori_table = GetInst("VCCustomMsgMgr"):GetMsgList()
      return ori_table and copy_table(ori_table) or {}
    end,
    showaddbtn = true,
    CheckData = function(_, data)
      if not next(data) then
        local newdata = {}
        table.insert(newdata, {
          isadd = true,
          name = GetS(1062) .. GetS(300197)
        })
        return newdata
      end
      return data
    end,
    OnRename = function(_, this, name)
      for i = 1, #this.m_Data do
        local broadcastData = this.m_Data[i]
        if broadcastData and broadcastData.name == name then
          ShowGameTips(GetS(300191))
          return false
        end
      end
      if this.m_SelectNode then
        local idx = this.m_SelectNode:getCustomData()
        if this.m_Data[idx] then
          this.m_Data[idx].name = name
          GetInst("VCCustomMsgMgr"):ModifyMsgName(this.m_Data[idx].id, name)
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.RENAME_BROADCAST, {
            id = this.m_Data[idx].id
          })
        end
      end
      this:UpdatePageView(#this.m_Data)
    end,
    OnDelete = function(_, this)
      if this.m_SelectNode then
        local idx = this.m_SelectNode:getCustomData()
        if this.m_Data[idx] then
          local id = this.m_Data[idx].id
          GetInst("VCCustomMsgMgr"):DeleteMsg(id)
          table.remove(this.m_Data, idx)
          if DataConfig[this.m_selectlib].CheckData then
            this.m_Data = DataConfig[this.m_selectlib]:CheckData(this.m_Data)
          end
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.DELETE_BROADCAST, {id = id})
        end
      end
      this:UpdatePageView(#this.m_Data)
      this.widgets.mainlist:setSelectedIndex(-1)
    end
  },
  [VisualCodeDef.selectorResource.basesetrank] = {
    title = GetS(301088),
    nodatadesc = GetS(301115),
    showaddbtn = false,
    menuenable = false,
    nodatacontr = 1,
    GetData = function(_)
      RankSetData:OnLoadData()
      local data = RankSetData:GetRankInfo()
      return data
    end
  },
  [VisualCodeDef.selectorResource.codeAnswer] = {
    title = GetS(300347),
    menuenable = true,
    nodatacontr = 0,
    GetData = function(_)
      local answerDB = GetInst("CodeAnswerMgr"):GetCodeAnswerDB()
      return answerDB and copy_table(answerDB) or {}
    end,
    showaddbtn = false,
    OnRename = function(_, this, name)
      if this.m_SelectNode then
        local idx = this.m_SelectNode:getCustomData()
        if this.m_Data[idx] then
          this.m_Data[idx].name = name
          GetInst("CodeAnswerMgr"):ModifyAnswerName(this.m_Data[idx].id, name)
          this:UpdateAnswerDesc(idx)
          if idx == this.widgets.mainlist:getSelectedIndex() + 1 then
            local paramList = {
              paramid = this.m_comdata.paramId,
              valuetype = this.m_comdata.valueType,
              value = this.m_Data[idx].id
            }
            GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
          end
        end
      end
      this:UpdatePageView(#this.m_Data)
    end,
    OnDelete = function(_, this)
      if this.m_SelectNode then
        local idx = this.m_SelectNode:getCustomData()
        if this.m_Data[idx] then
          local id = this.m_Data[idx].id
          GetInst("CodeAnswerMgr"):DeleteCodeAnswer(id)
          if idx == this.widgets.mainlist:getSelectedIndex() + 1 then
            local paramList = {
              paramid = this.m_comdata.paramId,
              valuetype = this.m_comdata.valueType,
              value = this.m_Data[idx].id
            }
            GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
          end
          table.remove(this.m_Data, idx)
          if DataConfig[this.m_selectlib].CheckData then
            this.m_Data = DataConfig[this.m_selectlib]:CheckData(this.m_Data)
          end
        end
      end
      this:UpdatePageView(#this.m_Data)
      this.widgets.mainlist:setSelectedIndex(-1)
      this:UpdateAnswerDesc(-1)
    end
  }
}

function VisualCodeSelectorLeftBoardList:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self:LinkUI()
  self.m_Data = {}
end

function VisualCodeSelectorLeftBoardList:OnShow(param, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self:RegisterEvent()
  if isInit then
    self.m_comdata = param
    self:SetCurSelectType(param.itype)
  end
end

function VisualCodeSelectorLeftBoardList:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftBoardList:OnRemove()
end

function VisualCodeSelectorLeftBoardList:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  local frame = self.mainPanel:getChild("boardlist")
  self.widgets.answerDesc = self.mainPanel:getChild("answerDesc")
  self.widgets.answerMask = self.widgets.answerDesc:getChild("mask")
  self.widgets.mainlist = frame:getChild("boardlist")
  self.widgets.addBtn = frame:getChild("add")
end

function VisualCodeSelectorLeftBoardList:GetResult()
  return self.result
end

function VisualCodeSelectorLeftBoardList:RegisterEvent()
  self.evKeyAddBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addBtn, UIEventType_Click, function(obj, context)
    self:OnCreateBoradCastClick(context)
  end)
  self.m_renders = FuiRegCallBack(self.widgets.mainlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItemRenderer then
      self:OnItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainlist, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick then
      self:OnItemClick(obj, context)
    end
  end)
end

function VisualCodeSelectorLeftBoardList:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.addBtn, self.evKeyAddBtn)
  if self.m_renders then
    FuiUnRegCallBack(self.widgets.mainlist, self.m_renders)
  end
  if self.m_eventkeys then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.mainlist, self.m_eventkeys)
  end
  self.m_renders = nil
  self.m_eventkeys = nil
end

function VisualCodeSelectorLeftBoardList:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    if self.m_Data[idx] then
      local curController = item:getController("c1")
      if self.m_Data[idx].isadd then
        local title = item:getChild("addtext")
        if title and self.m_Data[idx].name then
          title:setText(self.m_Data[idx].name)
        end
        curController:setSelectedIndex(1)
      else
        local title = item:getChild("title")
        if title and self.m_Data[idx].name then
          title:setText(self.m_Data[idx].name)
        end
        curController:setSelectedIndex(0)
        local menu = item:getChild("menu")
        if menu then
          menu:setVisible(DataConfig[self.m_selectlib].menuenable or false)
          if not DataConfig[self.m_selectlib].menuenable then
            return
          end
          if menu.click_cb_key then
            GetInst("MiniUIEventDispatcher"):removeEventListener(menu, menu.click_cb_key)
            menu.click_cb_key = nil
          end
          menu.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(menu, UIEventType_Click, function(obj, context)
            context:stopPropagation()
            local parent = obj:getParent()
            if parent then
              local tmdata = parent:getCustomData()
              local pos = context:getInput():getPosition()
              self.m_SelectNode = parent
              GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_SELECTOR_BOARDCAST_ITEMMENU, {
                pos = context:getInput():getPosition()
              })
            end
          end)
        end
      end
    end
  end
end

function VisualCodeSelectorLeftBoardList:OnItemClick(obj, context)
  local paramList
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local ix = item:getCustomData()
    if self.m_Data[ix] and self.m_Data[ix].isadd then
      self:OnCreateBoradCastClick()
      return
    end
    if self.m_Data[ix] then
      if self.m_comdata.defaultValue == self.m_Data[ix].id then
        paramList = {
          paramid = self.m_comdata.paramId,
          valuetype = self.m_comdata.valueType,
          value = ""
        }
        item:setSelected(false)
      else
        paramList = {
          paramid = self.m_comdata.paramId,
          valuetype = self.m_comdata.valueType,
          value = self.m_Data[ix].id
        }
        self:UpdateAnswerDesc(ix)
      end
    end
  elseif self.m_comdata.defaultValue then
    paramList = {
      paramid = self.m_comdata.paramId,
      valuetype = self.m_comdata.valueType,
      value = self.m_comdata.defaultValue
    }
  end
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftBoardList:OnCreateBoradCastClick(context)
  if #self.m_Data == 1 and self.m_Data[1].isadd then
    self.m_Data = {}
    self.widgets.mainlist:setSelectedIndex(-1)
  end
  local param = {
    type = VisualCodeDef.customType.MESSAGE,
    isNew = true
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, param)
end

function VisualCodeSelectorLeftBoardList:OnBroadcastEditClick()
  if self.m_SelectNode then
    local idx = self.m_SelectNode:getCustomData()
    if self.m_Data[idx] then
      local params = {
        type = VisualCodeDef.customType.MESSAGE,
        id = self.m_Data[idx].id
      }
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, params)
    end
  end
end

function VisualCodeSelectorLeftBoardList:OpenTriggerObjMenu(type, y, data)
  self.widgets.menu:setVisible(true)
  if y < 10 then
    y = 10
  end
  if 590 < y then
    y = 590
  end
  self.widgets.menu:setPosition(38, y)
end

function VisualCodeSelectorLeftBoardList:DelBroad(context)
  self.widgets.menu:setVisible(false)
end

function VisualCodeSelectorLeftBoardList:RenameBroad(context)
  self.widgets.menu:setVisible(false)
end

function VisualCodeSelectorLeftBoardList:UpdatePageView(itemcount)
  if itemcount then
    if 0 < itemcount then
      self.widgets.mainlist:setVirtual()
    end
    self.widgets.mainlist:setNumItems(itemcount)
  end
end

function VisualCodeSelectorLeftBoardList:SetCurSelectType(itype)
  if not itype or not DataConfig[itype] then
    return
  end
  self.m_selectlib = itype
  self.widgets.addBtn:setVisible(DataConfig[itype].showaddbtn)
  local frame = self.mainPanel:getChild("boardlist")
  local title = frame:getChild("title")
  if title then
    title:setText(DataConfig[itype].title)
  end
  self.m_Data = DataConfig[itype]:GetData()
  if DataConfig[self.m_selectlib].CheckData then
    self.m_Data = DataConfig[self.m_selectlib]:CheckData(self.m_Data)
  end
  local desc = self.mainPanel:getChild("notitle")
  if #self.m_Data == 0 then
    desc:setText(DataConfig[itype].nodatadesc or "")
    desc:setVisible(true)
  else
    desc:setVisible(false)
  end
  self:InitAnswerDesc()
  self:UpdatePageView(#self.m_Data)
  if self.m_comdata.defaultValue then
    for i = 1, #self.m_Data do
      if self.m_Data[i].id == self.m_comdata.defaultValue then
        self.widgets.mainlist:setSelectedIndex(i - 1)
        self:UpdateAnswerDesc(i)
        return
      end
    end
  else
    self.widgets.mainlist:setSelectedIndex(-1)
  end
end

function VisualCodeSelectorLeftBoardList:IsVisible()
  return self.mainPanel:isVisible()
end

function VisualCodeSelectorLeftBoardList:OnBroadcastRename(param)
  if self.m_SelectNode then
    local idx = self.m_SelectNode:getCustomData()
    if self.m_Data[idx] then
      local param = {
        maxCharLen = 30,
        emptyTips = GetS(300189)
      }
      param.oldText = self.m_Data[idx].name
      
      function param.callBack(text)
        if DataConfig[self.m_selectlib].OnRename then
          DataConfig[self.m_selectlib]:OnRename(self, text)
        end
      end
      
      GetInst("UGCCommon"):InputTextView(param)
    end
  end
end

function VisualCodeSelectorLeftBoardList:OnBroadcastDelete(param)
  if self.m_SelectNode then
    local idx = self.m_SelectNode:getCustomData()
    if self.m_Data[idx] then
      local param = {
        text = GetS(60063) .. (self.m_Data[idx].name or ""),
        callBack = function()
          if DataConfig[self.m_selectlib].OnDelete then
            DataConfig[self.m_selectlib]:OnDelete(self)
          end
        end
      }
      GetInst("VisualCodeInterface"):OpenConfirmTip(param)
    end
  end
end

function VisualCodeSelectorLeftBoardList:OnBroadcastCreate(param)
  if param and param.msg and param.name then
    table.insert(self.m_Data, param.msg)
    self:UpdatePageView(#self.m_Data)
  end
end

function VisualCodeSelectorLeftBoardList:OnBroadcastEdit(param)
  if param and param.id and param.msg then
    for i = 1, #self.m_Data do
      if self.m_Data[i].id == param.id then
        self.m_Data[i] = param.msg
        self:UpdatePageView(#self.m_Data)
        break
      end
    end
  end
end

function VisualCodeSelectorLeftBoardList:InitAnswerDesc()
  self.widgets.answerDesc:setVisible(false)
  UnFuiRegisterEvent(self.widgets.answerMask, UIEventType_TouchBegin, 101)
  UnFuiRegisterEvent(self.widgets.answerMask, UIEventType_TouchMove, 101)
  UnFuiRegisterEvent(self.widgets.answerMask, UIEventType_TouchEnd, 101)
  UnFuiRegisterEvent(self.widgets.answerMask, UIEventType_MouseWheel, 101)
  FuiRegisterEvent(self.widgets.answerMask, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:captureTouch()
    context:stopPropagation()
    self.prePos = context:getInput():getPosition()
  end), 101)
  FuiRegisterEvent(self.widgets.answerMask, UIEventType_TouchMove, cc.handler(self, function(this, context)
    local curPos = context:getInput():getPosition()
    local deltaX = curPos.x - self.prePos.x
    local deltaY = curPos.y - self.prePos.y
    local blocks = self.widgets.answerMask:getChild("blocks")
    if blocks then
      local pos = blocks:getPosition()
      blocks:setPosition(pos.x + deltaX, pos.y + deltaY)
    end
    self.prePos = curPos
  end), 101)
  FuiRegisterEvent(self.widgets.answerMask, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    self.prePos = nil
  end), 101)
  FuiRegisterEvent(self.widgets.answerMask, UIEventType_MouseWheel, cc.handler(self, function(this, context)
    local blocks = self.widgets.answerMask:getChild("blocks")
    if not blocks then
      return
    end
    local delta = context:getInput():getMouseWheelDelta()
    local lCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
    local rCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
    local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
    if ctrlIsDown then
      local dScale = 0 < delta and 0.05 or -0.05
      local curScale = blocks:getScale()
      blocks:setScale(curScale.x + dScale, curScale.y + dScale)
    else
      local size = self.widgets.answerMask:getSize()
      local offsetY = size.height / 7
      offsetY = 0 < delta and offsetY or -offsetY
      local curPos = blocks:getPosition()
      curPos.y = curPos.y + offsetY
      blocks:setPosition(curPos.x, curPos.y)
    end
    context:stopPropagation()
  end), 101)
end

function VisualCodeSelectorLeftBoardList:UpdateAnswerDesc(idx)
  if not (self.m_selectlib == VisualCodeDef.selectorResource.codeAnswer and idx) or idx > #self.m_Data or not self.m_Data[idx] then
    self.widgets.answerDesc:setVisible(false)
    return
  end
  local answerId = self.m_Data[idx].id
  local codeAns = GetInst("CodeAnswerMgr"):GetCodeAnswer(answerId)
  if not codeAns then
    MiniLog("UpdateAnswerDesc error ", codeAns)
    return
  end
  self.widgets.answerDesc:setVisible(true)
  local blocks = self.widgets.answerMask:getChild("blocks")
  if blocks then
    blocks:removeFromParent()
  end
  local title = self.widgets.answerDesc:getChild("title")
  title:setText(self.m_Data[idx].name or "")
  local component = GComponent:create()
  self.widgets.answerMask:addChild(component)
  component:setPosition(24, 10)
  component:setName("blocks")
  local blockJson = codeAns.blockJson
  local blockData = GetInst("UgcFileSystem"):Json2Table(blockJson)
  local cfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(blockData)
  self.luaNode = GetInst("VisualCodeCreater"):CreateNodeByParam(component, cfg)
  if self.luaNode then
    self.luaNode:RefreshLink(cfg.x or 0, cfg.y or 0)
    self.luaNode:SetPosition(0, 0)
    self.luaNode:GetUiNode():setScale(0.75, 0.75)
  end
end
