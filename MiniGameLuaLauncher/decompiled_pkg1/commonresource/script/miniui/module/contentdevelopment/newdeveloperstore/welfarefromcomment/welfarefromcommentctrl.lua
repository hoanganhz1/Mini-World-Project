local WelfareFromCommentCtrl = Class("WelfareFromCommentCtrl", ClassList.UIBaseCtrl)

function WelfareFromCommentCtrl:Create(param)
  return ClassList.WelfareFromCommentCtrl.new(param)
end

function WelfareFromCommentCtrl:Init(param)
  self.super:Init(param)
end

function WelfareFromCommentCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.widgets.toplist:setTouchable(false)
  self.view.widgets.toplist:setNumItems(#self.model:GetTopNames())
  self.view.widgets.toplist:setTouchable(true)
  self:SetSelctTab(1)
  if self.model:GetStoreType() == 2 then
    GetInst("NewDeveloperStoreInterface"):WelfareReport("-", "view")
  end
end

function WelfareFromCommentCtrl:Refresh()
  self.super:Refresh()
  if self.model:GetStoreType() == 1 then
    local index = self.view:GetCurrentIndex()
    SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", index))
  end
end

function WelfareFromCommentCtrl:Reset()
  self.super:Reset()
end

function WelfareFromCommentCtrl:Remove()
  self.super:Reset()
  self.view:closeAllPage()
  GetInst("MiniUIManager"):CloseUI("ItemFromAutoGen")
end

function WelfareFromCommentCtrl:FGUIHandleEvent(eventName)
end

function WelfareFromCommentCtrl:ToplistClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  self:SetSelctTab(index)
end

function WelfareFromCommentCtrl:ToplistItemRenderer(comp, idx, obj)
  local name = self.model:GetTopName(idx + 1)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if itemObj then
    self.view:TopButtonRenderer(itemObj, name)
  end
end

function WelfareFromCommentCtrl:GetCreateParam(index)
  local cparam = {}
  local tabClassName = self.model:GetClassName(index)
  if tabClassName then
    cparam.name = tabClassName
    cparam.classlua = tabClassName .. "AutoGen"
    cparam.packagename = "NewDeveloperStore"
    cparam.index = index
    cparam.param = self.model:GetParam(index)
  end
  return cparam
end

function WelfareFromCommentCtrl:SetSelctTab(luaindex, contentData)
  self.selctTab = luaindex
  local c_index = luaindex - 1
  if 0 <= c_index and c_index < self.view.widgets.toplist:numChildren() then
    self.view.widgets.toplist:setSelectedIndex(c_index)
    self.view.widgets.toplist:scrollToView(c_index)
    local itemIndex = self.view.widgets.toplist:childIndexToItemIndex(c_index) + 1 or 1
    if itemIndex < 1 then
      itemIndex = 1
    end
    if not self.view:GetPageCodeCtrl(itemIndex) then
      local param = self:GetCreateParam(luaindex, contentData)
      self.view:CreatePage(param)
      self.view:ShowPage(itemIndex)
    else
      self.view:ShowPage(itemIndex, self.model:GetParam())
    end
  end
  if self.model:GetStoreType() == 1 then
    SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", luaindex))
  end
end

function WelfareFromCommentCtrl:GetSelctTab()
  return self.selctTab or 1
end
