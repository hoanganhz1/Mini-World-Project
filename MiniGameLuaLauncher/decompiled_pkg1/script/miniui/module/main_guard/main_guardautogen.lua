local main_guardAutoGen = Class("main_guardAutoGen", ClassList.MiniUICommonNodeClass)
local main_guardCtrl, main_guardModel, main_guardView = GetInst("MiniUIManager"):GetMVC("main_guardAutoGen")
local nodeItems = {}

function main_guardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_guardAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function main_guardAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_guardAutoGen:onHide()
  self.ctrl:Reset()
end

function main_guardAutoGen:onRemove()
  if main_guardModel.intervalKey then
    GetInst("MiniUIScheduler"):unreg(main_guardModel.intervalKey)
    main_guardModel.intervalKey = nil
  end
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_guardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_rules, UIEventType_Click, function(obj, context)
    if self.Btn_rulesClick then
      self:Btn_rulesClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_items, UIEventType_ClickItem, function(obj, context)
    if self.List_itemsClickItem then
      self:List_itemsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_items, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_itemsItemRenderer then
      self:List_itemsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_not_clickable, UIEventType_Click, function(obj, context)
    if self.Btn_not_clickableClick then
      self:Btn_not_clickableClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_guard, UIEventType_Click, function(obj, context)
    if self.Btn_guardClick then
      self:Btn_guardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  local nodeItem
  for i = 1, 4 do
    nodeItem = main_guardView.widgets.list_items:getChildAt(i - 1)
    GetInst("MiniUIEventDispatcher"):addEventListener(nodeItem, UIEventType_RollOver, function(obj, context)
      self:ShowItemTips(index, obj, self.select_grid_index)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(nodeItem, UIEventType_RollOut, function(obj, context)
      self:HideItemTips()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(nodeItem, UIEventType_Click, function(obj, context)
      self:ShowMobileTips_OnClick(obj, context)
    end)
  end
end

function main_guardView:GetHandleNodes()
  main_guardView.widgets = {}
  main_guardView.widgets.tpCtrl = self.root:getController("tpGuard")
  main_guardView.widgets.list_items = self.root:getChild("list_items")
  main_guardView.widgets.btn_rules = self.root:getChild("btn_rules1")
  main_guardView.widgets.list_items = self.root:getChild("list_items")
  main_guardView.widgets.btn_close = self.root:getChild("btn_close")
  main_guardView.widgets.icon_star1 = self.root:getChild("icon_star1")
  main_guardView.widgets.icon_star2 = self.root:getChild("icon_star2")
  main_guardView.widgets.icon_star3 = self.root:getChild("icon_star3")
  main_guardView.widgets.timeTxt = self.root:getChild("r_title_text1")
  main_guardView.widgets.btn_guard_txt = self.root:getChildByPath("btn_guard.n1")
  main_guardView.widgets.btn_guard = self.root:getChild("btn_guard")
  main_guardView.widgets.title_guide = self.root:getChild("title_guide")
  main_guardView.widgets.btn_not_clickable = self.root:getChild("btn_not_clickable")
  main_guardView.widgets.bg = self.root:getChild("n0")
  main_guardView.widgets.newbieMask = self.root:getChild("n26")
  main_guardView.widgets.btn_not_clickTxt = self.root:getChildByPath("btn_not_clickable.n1")
  main_guardView.widgets.bottomTxt = self.root:getChild("r_title_award")
  local str = GetS(101318)
  str = string.gsub(str, "\\n", "\n")
  main_guardView.widgets.title_guide:setText(str)
  main_guardModel:LoadMissionLuaConfig()
end

function main_guardView:intervalCall()
  if not main_guardView.widgets then
    return
  end
  local status = GetInst("MainGuardManager").status or {}
  if status.join_status and status.join_status == 1 then
    if status.finish_time then
      if status.finish_time - getServerTime() <= 0 then
        status.join_status = 2
        main_guardView:refreshView(status)
      else
        main_guardView.widgets.timeTxt:setText(main_guardView:getTimeStr(status.finish_time or 0))
      end
    end
  elseif main_guardModel.intervalKey then
    GetInst("MiniUIScheduler"):unreg(main_guardModel.intervalKey)
    main_guardModel.intervalKey = nil
  end
end

function main_guardView:setRewardList()
  local status = GetInst("MainGuardManager").status or {}
  local showItemCount = status.join_status and status.join_status == 0 and 3 or status.sign_count or 0
  local bonus = GetInst("MainGuardManager").guardRewardList[showItemCount + 1].bonus
  for i = 1, 4 do
    if bonus[i] then
      main_guardView.widgets.list_items:setNumItems(i)
      nodeItems[i] = main_guardView.widgets.list_items:getChildAt(i - 1)
      local text = nodeItems[i]:getChild("loader_number")
      text:setText("")
      local _transIn = nodeItems[i]:getTransition("effect_in")
      GetInst("MiniUIComponents"):run(_transIn, "Transition.play")
    else
      main_guardView.widgets.list_items:setNumItems(i - 1)
    end
  end
  threadpool:delay(0.45, function()
    for k, v in ipairs(bonus) do
      local item = nodeItems[k]
      if item then
        item.itemId = v.itemId
        local text = item:getChild("loader_number")
        local icon = tolua.cast(item:getChild("loader_item"), "miniui.GLoader")
        icon:setTexture(MiniuiGetItemIconTexture(v.itemId))
        text:setText("x" .. tostring(v.num))
        local _transOut = item:getTransition("effect_out")
        GetInst("MiniUIComponents"):run(_transOut, "Transition.play")
      end
    end
  end)
end

function main_guardView:refreshView(val)
  local status = val and val or GetInst("MainGuardManager").status or {}
  if not status.sign_count then
    self.widgets.icon_star1:setVisible(false)
    self.widgets.icon_star2:setVisible(false)
    self.widgets.icon_star3:setVisible(false)
  else
    self.widgets.icon_star3:setVisible(status.sign_count >= 3)
    self.widgets.icon_star2:setVisible(status.sign_count >= 2)
    self.widgets.icon_star1:setVisible(status.sign_count >= 1)
  end
  if status.join_status == 2 then
    main_guardView.widgets.tpCtrl:setSelectedIndex(3)
    main_guardView.widgets.btn_guard_txt:setText(GetS(101305))
  elseif status.join_status == 1 then
    if status.sign_status == 2 then
      main_guardView.widgets.tpCtrl:setSelectedIndex(2)
      main_guardView.widgets.btn_not_clickTxt:setText(GetS(101302))
    elseif status.sign_status == 1 then
      main_guardView.widgets.tpCtrl:setSelectedIndex(1)
      main_guardView.widgets.btn_guard_txt:setText(GetS(101303))
    elseif status.sign_status == 0 then
      main_guardView.widgets.tpCtrl:setSelectedIndex(2)
      main_guardView.widgets.btn_not_clickTxt:setText(GetS(101303))
    end
    main_guardView.widgets.timeTxt:setText(self:getTimeStr(status.finish_time or 0))
    if not main_guardModel.intervalKey then
      main_guardModel.intervalKey = GetInst("MiniUIScheduler"):reg(main_guardView.intervalCall, 0.85, 100000, 0, false)
    end
  elseif status.join_status == 0 then
    local isClicked = getkv("main_guard_isClicked")
    if not isClicked then
      main_guardView.widgets.tpCtrl:setSelectedIndex(4)
      setkv("main_guard_isClicked", 1)
    else
      main_guardView.widgets.tpCtrl:setSelectedIndex(0)
    end
    main_guardView.widgets.btn_guard_txt:setText(GetS(101304))
  end
  main_guardView:setRewardList()
end

function main_guardView:getTimeStr(val)
  local nowTime = getServerTime()
  local diff = val - nowTime
  if diff <= 0 then
    return "0" .. GetS(101306) .. "       00\239\188\15400\239\188\15400"
  end
  return string.format("%d", diff / 86400) .. GetS(101306) .. "       " .. main_guardView:formatStr(string.format("%d", diff % 86400 / 3600)) .. "\239\188\154" .. main_guardView:formatStr(string.format("%d", diff % 3600 / 60)) .. "\239\188\154" .. main_guardView:formatStr(string.format("%d", diff % 60))
end

function main_guardView:formatStr(val)
  if string.len(val) < 2 then
    return "0" .. val
  else
    return val
  end
end
