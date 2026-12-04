local BlockWikiTip = ClassEx("BlockWikiTip", ClassList.UIEditorBaseNode)

function BlockWikiTip:Create(param)
  return ClassList.BlockWikiTip.new(param)
end

function BlockWikiTip:Init(param)
  self.super:Init(param)
  self.root = param.root
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self:InitUI()
  self.item = nil
  self.luaBlock = nil
end

function BlockWikiTip:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function BlockWikiTip:Show()
end

function BlockWikiTip:Hide()
end

function BlockWikiTip:InitUI()
end

function BlockWikiTip:CreateBlockWiki(luaBlock, root)
  if self.item or not root then
    return
  end
  if not (luaBlock and luaBlock.cfg) or not luaBlock.cfg.ID then
    return
  end
  if luaBlock.uiNode and not tolua.isnull(luaBlock.uiNode) and luaBlock:GetBlockType() ~= VSBlockType.TriggerBlock then
    if not (luaBlock and luaBlock.cfg) or not luaBlock.cfg.ID then
      return
    end
    local def = GetInst("VisualCodeDataManager"):GetBlockDef(luaBlock.cfg.ID, luaBlock:GetMenuType())
    if not def then
      return
    end
    local notes, params, output = self:GetDefData(def)
    if notes == "" and params == "" and output == "" then
      return
    end
    self.item = UIPackage:createObject("ugc_visualcode", "BlockWikiItem")
    local mask = self.item:getChild("mask")
    local list = self.item:getChild("list")
    local name = def and def.cfgName
    local title = self.item:getChild("title")
    title:setText(name or "")
    local size = title:getTextSize()
    title:setSize(size.width, size.height)
    FuiRegCallBack(list, "GList.itemRenderer", function(comp, idx, obj)
      self:ListItemRenderer(comp, idx, obj, notes, params, output)
    end)
    list:setNumItems(1)
    local childs = list:getChildren()
    local text = childs[1]:getChild("text")
    local size = text:getTextSize()
    local listSize = list:getSize()
    if size.height > listSize.height then
      local maxHeight = 400
      local res = math.min(size.height + 10, maxHeight)
      list:setSize(listSize.width, res)
    end
    local detail = self.item:getChild("detailBtn")
    if def.NotesDetailSwitch == 1 and not isAbroadEvn() then
      detail:setVisible(true)
    else
      detail:setVisible(false)
    end
    local pos = detail:getPosition()
    local size = self.item:getSize()
    self.item:setSize(size.width, pos.y + 48)
    local gpos = luaBlock.uiNode:localToGlobal({x = 0, y = 0})
    local pos = root:globalToLocal(gpos)
    local height = luaBlock:GetLinkHeight()
    local size = self.item:getSize()
    self.item:setPosition(pos.x - 5 - size.width, pos.y - size.height / 2 + height / 2)
    root:addChild(self.item)
    self:AdjustPos(self.item, self.item:getChild("arrow"), luaBlock)
    FuiRegEventAutoRecycle(self.item, UIEventType_RollOver, cc.handler(self, function(this, context)
      self:UnRegisterCloseBlockWikiUpdate()
    end), tag)
    FuiRegEventAutoRecycle(self.item, UIEventType_RollOut, cc.handler(self, function(this, context)
      self:RegisterCloseBlockWikiUpdate()
    end), tag)
    FuiRegEventAutoRecycle(mask, UIEventType_TouchBegin, cc.handler(self, function(this, context)
      context:stopPropagation()
    end), tag)
    FuiRegEventAutoRecycle(detail, UIEventType_Click, cc.handler(self, function(this, context)
      context:stopPropagation()
      local types = {
        [1] = "2340",
        [2] = "2343",
        [3] = "2341",
        [5] = "2342"
      }
      local def = GetInst("VisualCodeDataManager"):GetBlockDef(luaBlock.cfg.ID, luaBlock:GetMenuType())
      if not def then
        return
      end
      local typ = types[def.Type] or types[1]
      local url = string.format("https://dev-wiki.mini1.cn/cyclopdeia?wikiMenuId=2&wikiId=%s#block%s", typ, luaBlock.cfg.ID)
      if GetClientInfo():isPC() then
        gFunc_openBrowserUrl(url, 1)
      else
        gFunc_openBrowserUrl(url, 2)
      end
    end), tag)
  end
end

function BlockWikiTip:CloseBlockWiki()
  if self.item then
    self.item:removeFromParent()
  end
  self.item = nil
  self.luaBlock = nil
end

function BlockWikiTip:EventTab()
  local switch = {
    [VisualCodeDef.msg.OPEN_BLOCK_WIKI_VIEW] = function(eventName, param)
      if not param or not param.luaBlock then
        return
      end
      self.luaBlock = param.luaBlock
      self:CreateBlockWiki(param.luaBlock, param.blockWikiRoot)
    end,
    [VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW] = function(eventName, param)
      self:CloseBlockWiki()
    end,
    [VisualCodeDef.msg.MOUSE_ROLLOUT_BLOCK] = function(eventName, param)
      if not self.luaBlock or self.luaBlock ~= param.luaBlock then
        return
      end
      self:RegisterCloseBlockWikiUpdate()
    end,
    [VisualCodeDef.msg.MOUSE_ROLLOVER_BLOCK] = function(eventName, param)
      if not param or not param.luaBlock then
        return
      end
      if self.luaBlock ~= param.luaBlock then
        self:CloseBlockWiki()
        return
      end
      self:UnRegisterCloseBlockWikiUpdate()
    end,
    [VisualCodeDef.msg.CLICK_EMPTY] = function(eventName, param)
      self:Hide()
      self:CloseBlockWiki()
    end,
    [VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST] = function(eventName, param)
      self:Hide()
      self:CloseBlockWiki()
    end,
    [VisualCodeDef.msg.BLOCK_TEMPLETE_LIST_OPEND] = function(eventName, param)
      self:Hide()
      self:CloseBlockWiki()
    end,
    [VisualCodeDef.msg.CLOSE_EVENT_LIST] = function(eventName, param)
      self:Hide()
      self:CloseBlockWiki()
    end
  }
  return switch
end

function BlockWikiTip:UnRegisterCloseBlockWikiUpdate()
  if self.OpenBlockWikiUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.OpenBlockWikiUpdateHandle)
  end
  self.OpenBlockWikiUpdateHandle = nil
end

function BlockWikiTip:RegisterCloseBlockWikiUpdate()
  self:UnRegisterCloseBlockWikiUpdate()
  self.OpenBlockWikiUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    self:UnRegisterCloseBlockWikiUpdate()
    self:CloseBlockWiki()
  end, 0.1, -1, 0.1, false)
end

function BlockWikiTip:GetDefData(def)
  local showParam = ""
  local notes = ""
  local outPut = ""
  if not def then
    return notes, showParam, outPut
  end
  if def.TranParam then
    local params = def.TranParam
    if type(params) == "string" then
      params = string.split(def.TranParam, "|")
    end
    for idx, value in ipairs(params or {}) do
      if value ~= "" then
        local def = GetInst("VisualCodeDataManager"):GetBlockDef(tonumber(value))
        if def and def.BlockName then
          showParam = showParam .. def.BlockName .. (idx == #params and "\227\128\130" or "\227\128\129")
        end
      end
    end
    if showParam ~= "" then
      showParam = GetS(13056) .. ": #c2680ec" .. showParam .. "#n"
    end
  end
  if def.Notes and type(def.Notes) == "number" and GetS(def.Notes) ~= "" then
    notes = "" .. GetS(305101) .. ": " .. GetS(def.Notes)
  end
  if (def.blockType == VSBlockType.Boolean or def.blockType == VSBlockType.Variable or def.blockType == VSBlockType.CustomVar) and def.output > 0 then
    local paramCsvDef = GetInst("VisualCodeDataManager"):GetCheckTypeName(def.output)
    if paramCsvDef then
      outPut = "" .. GetS(300264) .. ": " .. paramCsvDef.Name
    end
  end
  return notes, showParam, outPut
end

function BlockWikiTip:ListItemRenderer(comp, idx, obj, notes, showParam, outPut)
  local result = GenerateUBBStr(string.format([[
%s


%s%s]], notes, showParam, outPut))
  local text = obj:getChild("text")
  text:setText(result)
  obj:setHeight(text:getTextSize().height)
end

function BlockWikiTip:AdjustPos(root, arrow, luaBlock)
  local windowWidth, windowHeight = GetClientInfo():getClientWindowSize(0, 0)
  local size = root:getSize()
  local gMinPos = root:localToGlobal({x = 0, y = 0})
  local gMaxPos = root:localToGlobal({
    x = 0,
    y = size.height
  })
  if 0 > gMinPos.y then
    local diff = math.abs(gMinPos.y)
    local pos = root:getPosition()
    root:setPosition(pos.x, pos.y + diff)
  end
  if windowHeight < gMaxPos.y then
    local diff = math.abs(gMaxPos.y - windowHeight)
    local pos = root:getPosition()
    root:setPosition(pos.x, pos.y - diff)
  end
  local gpos = luaBlock.uiNode:localToGlobal({x = 0, y = 0})
  local pos = root:globalToLocal(gpos)
  local height = luaBlock:GetLinkHeight()
  arrow:setPosition(pos.x + 5, pos.y + height / 2)
end
